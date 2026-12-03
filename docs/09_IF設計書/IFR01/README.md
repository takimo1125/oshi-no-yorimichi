# IFR01 Stripe の Webhook の受信

## 処理概要

- Stripe からの知らせ（Webhook）を受け、展示プラスの契約の状態を `t_subscription` に反映する
- 入口は `POST /api/v1/webhooks/stripe`。ホストは `api.oshi-no-yorimichi.com`（開発は `api.dev.oshi-no-yorimichi.com`）
- 署名を確かめたら、その場で反映して 2xx を返す。イベントの中身は使わず、Stripe から最新の契約（subscription）を取り直して `t_subscription` に上書きする
- 同じイベントが 2 回来ても、順番が入れ替わっても、結果は同じ（冪等）
- 参照：機能一覧 G-02、[G-02-1・G-02-2](../../04_ユーザーストーリー/ストーリー/G_有料プラン.md#g-02-支払いの反映)、[データモデル：t_subscription](../../08_データモデル/README.md#t_subscription)
- 判断の理由は [ADR-0020](../../12_ADR/0020-StripeのWebhookは契約を取り直して上書きする.md)

## 相手と方向

| 項目 | 内容 |
| --- | --- |
| 方向 | 受信（Stripe → このサービス） |
| 相手 | Stripe |
| 入口 | 公開 ALB（WAF 付き）→ Gin（`presentation/http`） |
| 呼び方 | `POST`。本文は Stripe のイベント（JSON） |

- API 設計書の API には数えません（[URLリソース設計](../../07_API設計書/URLリソース設計.md#コード体系と採番)）。

## 認証

Stripe の署名で確かめます。これが、この入口の守りの全部です。

- Cognito のトークンは使いません。認証の middleware は、このパスを通します（[認証とセッション](../../07_API設計書/README.md#認証とセッション)）
- Gin は `api.` のホストで公開していて、秘密のヘッダーは使いません（[ADR-0011](../../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。Stripe は、公開 ALB の `api.` のホストへ直接送ります。
- WAF の本文を見るルールから、このパスを外します。外すパスは、上の入口のパスと一致させます（[インフラ設計：WAF](../../11_インフラ設計/README.md#waf)）
- Webhook の署名の秘密は、SSM Parameter Store の SecureString に置きます（[インフラ設計：秘密の値](../../11_インフラ設計/README.md#秘密の値)）
- 署名の確かめ方（[Stripe：Webhook](https://docs.stripe.com/webhooks)）
  - 署名のヘッダーは `Stripe-Signature`
  - 本文は、加工せずにそのまま使う
  - 許す時刻のずれは、公式ライブラリの既定の 5 分
- 署名が合わないときは、反映せず、400 を返します

## 送受信する内容

### 受けるイベント

次の 4 つだけを受けます。

| イベント | 起こるとき |
| --- | --- |
| `checkout.session.completed` | Checkout（申し込み）が完了した |
| `customer.subscription.updated` | 契約が変わった（更新・解約の予約と取り消し・状態の変化） |
| `customer.subscription.deleted` | 契約が終わった |
| `invoice.payment_failed` | 支払いに失敗した |

- 上の 4 つ以外のイベントは、反映せず、2xx で応じます。Stripe 側の Webhook の設定でも、この 4 つに絞ります

### 反映の中身

1. 署名を確かめる
2. イベントのイベント ID の印が Redis にあれば、すでに処理したイベントとして、2xx を返して終える（印は、ここでは付けない）
3. イベントの Customer の ID で、利用者（`t_subscription` の行）を引く
4. Stripe の API（[IFS01](../IFS01/README.md)）で、Customer の契約を一覧し、取り直す契約を 1 つ選ぶ。終わっていない契約（状態が `canceled`・`incomplete_expired` でないもの）があれば、それを使う。なければ、いちばん新しく作られた契約を使う。イベントの中身は、状態の判断に使わない
5. `t_subscription` の行をロック（`SELECT ... FOR UPDATE`）して、取り直した契約で上書きする
6. 反映が成功したら、イベント ID の印を Redis に付ける（3 日で消える）。印を付けられなかった（Redis に届かない）ときも、失敗にしない
7. 2xx を返す

- 取り直す契約の選び方の理由：申し込み直した人は、終わった契約と新しい契約が同じ Customer に並ぶ。終わっていない契約を先に選ぶので、古い契約の遅れて届いたイベントで、有効な契約を上書きしない（`t_subscription` は 1 人 1 行。[データモデル](../../08_データモデル/README.md#t_subscription)）
- 利用者と Stripe の Customer は 1 対 1 です。Checkout の開始（[API85](../../07_API設計書/API85/README.md)）で、Customer を先に作って `t_subscription.stripe_customer_id` に保存し、Checkout のセッションに `customer` と `client_reference_id`（利用者の公開 ID）を渡します。Webhook は Customer の ID で行を引きます
- 行をロックして上書きするので、同時に 2 つのイベントが来ても、あとから取り直した契約が残ります

`t_subscription` の更新は、次のとおりです（列の意味は [データモデル](../../08_データモデル/README.md#t_subscription) が正本）。

| 列 | 更新 |
| --- | --- |
| `stripe_customer_id`・`stripe_subscription_id` | 取り直した契約の値 |
| `status` | 取り直した契約の状態の写し |
| `current_period_end_at` | 支払い済みの期間の終わり |
| `is_cancel_scheduled` | 次回の自動更新を止める予約が入っているか |
| `checkout_started_at` | 契約が有効になったら NULL に戻す |
| `stripe_checkout_session_id` | 変えない（[API85](../../07_API設計書/API85/README.md) が入れる） |
| `stripe_synced_at` | 最後に反映した時刻（日本時間の今の時刻） |
| `updated_at` | 今の時刻 |
| `portal_returned_at` | 変えない（[API90](../../07_API設計書/API90/README.md) が入れる） |

- 反映の中身の 4・5（契約の取り直しと上書き）は、Webhook を待たずに [API90](../../07_API設計書/API90/README.md)・[API95](../../07_API設計書/API95/README.md) からも呼ぶ。理由：[ADR-0025](../../12_ADR/0025-Webhookが届かない場面ではAPIからStripeに確かめる.md)（Webhook が届かないとき、ポータルで何も変えなかったときや反映が失敗し続けているときも、Stripe の答えで状態を確かめる）
- `portal_returned_at` が `stripe_synced_at` より新しい間、API84 は「解約の反映の確認中」を返します（[API84](../../07_API設計書/API84/README.md)）。Webhook を反映すると `stripe_synced_at` が新しくなり、この状態が終わります
- 有料権限は、この反映の結果だけで決めます。ブラウザが Stripe から戻ったことでは決めません（G-02）

## 受ける側・呼ぶ側

| 区分 | 内容 |
| --- | --- |
| 受ける側 | Gin の Webhook ハンドラー（`presentation/http`）。`subscription` 集約のユースケースを呼ぶ |
| 呼ぶ先 | [IFS01](../IFS01/README.md)（契約の取得）、DB（`t_subscription`） |
| 非同期 | 契約の反映は、受けたその場で行う（ワーカーには渡さない）。契約が DB に見つからないときの Slack の知らせだけは、Gin が仕事用のキューに JOB13「運用の知らせ」を入れ、ワーカーが送る。Gin は Slack を直接呼ばない |
| 関係する API | [API84](../../07_API設計書/API84/README.md)（読む）、[API85](../../07_API設計書/API85/README.md)（`stripe_checkout_session_id`・`checkout_started_at` を入れる）、[API90](../../07_API設計書/API90/README.md)（`portal_returned_at` を入れ、ここと同じ契約の取り直しを呼ぶ）、[API94](../../07_API設計書/API94/README.md)（`checkout_started_at` を戻す）、[API95](../../07_API設計書/API95/README.md)（ここと同じ契約の取り直しを呼ぶ）、[API82](../../07_API設計書/API82/README.md)（退会のとき自動更新を止める。反映は Webhook でも受ける） |

## エラーとリトライ

- 署名が合わない：反映しない。400 を返す
- 4 つ以外のイベント：2xx で無視する
- 契約が `t_subscription` に見つからない（Customer の ID に対応する行がない）：エラーをログに出し、運用の Slack（`#oshi-ops`。[IFS03](../IFS03/README.md)）に知らせ、2xx を返す。Slack への知らせは、Gin が JOB13 を仕事用のキューに入れ、ワーカーが送る。JOB13 をキューに入れられなかったときは、5xx を返して Stripe に再送させる。ワーカーは JOB13 の印を Redis に置き、Redis に届かないときは、送らずに失敗として扱い、SQS の再試行に任せる
- 反映の途中で失敗した（Stripe の API が答えない・DB に書けない）：2xx を返さず、5xx で応じる。このときは、イベント ID の印を付けない。Stripe が、あとで同じイベントを送り直すので、そのとき反映し直す。失敗したことは ERROR で記録する
- イベント ID の印を付けられなかった（Redis に届かない）：反映は済んでいるので、2xx を返してよい。印の役目は Stripe の API を無駄に呼ばないことだけで、再送されても上書きの結果は同じ
- Stripe の再送：本番は最長 3 日、テストモードは数時間のうちに 3 回（[Stripe：Webhook](https://docs.stripe.com/webhooks)）
- 再送されたイベントも、順番が入れ替わったイベントも、取り直すので、そのときの最新の契約で上書きされる

## 冪等性

- 反映は、Stripe の最新の契約で上書きするだけです。同じイベントが 2 回来ても、順番が入れ替わっても、最後の状態は Stripe の契約と同じになります
- 同じイベントを 2 回処理しないよう、イベント ID で重複を判定します。判定が漏れても、上書きの結果は同じです
- 重複の判定は Redis の印で行い、3 日で消えるようにします。印は、反映が成功してから付けます（失敗したイベントを、再送で反映し直すため）。印の役目は、Stripe の API を無駄に呼ばないことだけなので、DB には持ちません
- `uk_t_subscription_stripe_subscription`（`stripe_subscription_id`）・`uk_t_subscription_user`（`user_id`）・`uk_t_subscription_stripe_customer`（`stripe_customer_id`）の一意制約が、行の重複を最後に防ぎます
- 同時に 2 つのイベントが来たときは、`t_subscription` の行のロックで順に書き込む（上の「反映の中身」）

## 関連

- [IFS01](../IFS01/README.md)：Stripe の API
- [インフラ設計：WAF](../../11_インフラ設計/README.md#waf)・[API](../../11_インフラ設計/README.md#api)
- [ADR-0011](../../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)
- [画面設計書 UIS38](../../06_画面設計書/UIS38/README.md)・[UIS40](../../06_画面設計書/UIS40/README.md)・[UIS42](../../06_画面設計書/UIS42/README.md)
