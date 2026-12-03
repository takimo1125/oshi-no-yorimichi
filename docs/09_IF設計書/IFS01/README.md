# IFS01 Stripe の API

## 処理概要

- 展示プラスの申し込み・契約管理・契約の確認のために、Gin が Stripe の API を呼ぶ
- 契約と支払いの正本は Stripe。`t_subscription` は写しで、Stripe の契約が正（[データモデル](../../08_データモデル/README.md#t_subscription)）
- カードの入力・解約・カードの変更・請求書の閲覧は、Stripe の画面（Checkout・カスタマーポータル）で行う。このサービスには作らない（G-01）
- 参照：機能一覧 G-01・G-02
- 退会のときの自動更新の停止が失敗しても退会は失敗させない理由は、Stripe の障害で退会を止めないため（退会はいつでもできるべきで、外のサービスの都合で断らない）、Stripe へ渡す個人データの理由は [ADR-0022](../../12_ADR/0022-AWSは個人データの提供に当たらないとしStripeには申し込みで同意を得る.md)

## 相手と方向

| 項目 | 内容 |
| --- | --- |
| 方向 | 送信（このサービス → Stripe） |
| 相手 | Stripe の API |
| 経路 | Gin のタスク → NAT → インターネット（[インフラ設計：ネットワーク](../../11_インフラ設計/README.md#ネットワーク)） |
| 呼ぶ場所 | `infrastructure` の stripe（[バックエンド](../../03_開発規約/バックエンド.md#internal)）。`application` に置く外部サービスの interface を実装する |

## 認証

- Stripe の API の鍵は、SSM Parameter Store の SecureString に置きます（[インフラ設計：秘密の値](../../11_インフラ設計/README.md#秘密の値)）
- 鍵は、コード・ログ・トレースに出さない
- 本番と開発で、別の鍵を使う。開発（手元を含む）は、Stripe のテストモードの鍵を使う
- 価格の ID（月額 300 円（税込）の価格）は、環境変数 `STRIPE_PRICE_ID` で持ち、値は SSM Parameter Store の `/oshi/stripe/price-id` に置く

## 送受信する内容

| 操作 | 呼ぶ API ID | 目的 | 受け取るもの |
| --- | --- | --- | --- |
| 顧客（Customer）を作る | [API85](../../07_API設計書/API85/README.md) | Checkout の前に、利用者に対応する Stripe の顧客がなければ作る | 顧客の ID。`t_subscription.stripe_customer_id` に保存する |
| Checkout のセッションを作る | [API85](../../07_API設計書/API85/README.md) | 申し込みを始める | Checkout の URL。Next.js へ返し、利用者を Stripe の画面へ進める |
| カスタマーポータルのセッションを作る | [API86](../../07_API設計書/API86/README.md) | 解約・取り消し・カードの変更・請求書の閲覧 | ポータルの URL |
| 契約を取得する | [IFR01](../IFR01/README.md)（Webhook の反映）・[API90](../../07_API設計書/API90/README.md)・[API95](../../07_API設計書/API95/README.md) | 顧客の契約を一覧し、終わっていない契約（状態が `canceled`・`incomplete_expired` でないもの）があればそれを、なければいちばん新しく作られた契約を選んで、`t_subscription` を上書きする。理由：申し込み直した人は、終わった契約と新しい契約が同じ顧客に並ぶので、古い契約で有効な契約を上書きしないため | 契約の状態・期間の終わり・解約の予約・顧客の ID・契約の ID |
| Checkout のセッションを失効させる | [API94](../../07_API設計書/API94/README.md) | Checkout を中断して戻った人が申し込み直せるよう、前のセッションを使えなくする（Stripe の「Expire a Checkout Session」） | 失効できたか。支払い済みのセッションは失効できない |
| Checkout のセッションを取得する | [API85](../../07_API設計書/API85/README.md)・[API95](../../07_API設計書/API95/README.md) | API85：確認中の申し込みのセッションがまだ開いているかを確かめ、開いていれば同じ Checkout へ進ませる。API95：24 時間をすぎても有効にならない申し込みで、前のセッションが失効したか・支払い済みかを確かめる | セッションの状態（`status`）と、開いているセッションの URL（`url`） |
| 次回の自動更新を止める | [API82](../../07_API設計書/API82/README.md) | 退会を受け付けたとき、自動更新を止める | 反映の確認のため、契約を取り直す |

- 利用者と Stripe の顧客は 1 対 1 です。Checkout の開始（API85）で、顧客がまだなければ先に作り、`t_subscription.stripe_customer_id` に保存してから、Checkout のセッションに `customer` と `client_reference_id`（利用者の公開 ID）を渡します。Webhook は、顧客の ID から利用者を引きます（[IFR01](../IFR01/README.md)）。理由：subscription モードで `customer` を渡さないと、Checkout は毎回新しい顧客を作るため（[Stripe：Checkout Session の作成](https://docs.stripe.com/api/checkout/sessions/create)）
- Stripe へ渡す個人データは、利用者の公開 ID だけです（顧客の作成と `client_reference_id`）。メールアドレスやユーザー名は渡しません。メールアドレスとカード情報は、利用者が Checkout の画面で Stripe に直接入力します（[プライバシーポリシー](../../13_規約原稿/privacy.md) の 5）
- Checkout の戻り先は `/plus/checkout/return?result=success`・`?result=canceled`（UIS40）、カスタマーポータルの戻り先は `/plus/portal/return`（UIS42）です（[画面のパス](../../06_画面設計書/README.md#画面のパス)）。
- Checkout の戻り先の URL に付ける `result`（`success`・`canceled`）は、表示の手がかりにだけ使います。契約の判定には使いません（[API85](../../07_API設計書/API85/README.md)・[UIS40](../../06_画面設計書/UIS40/README.md)）
- Checkout のセッションを取得したとき、`status` は `open`（進行中。支払いの処理は始まっていない）・`complete`（完了。支払いの処理は続いていることがある）・`expired`（失効。以降の処理はない）のどれかで、`url`（`ui_mode` が `hosted_page` のセッション）は、セッションが有効な間だけ返る。API85 は、`status` が `open` で `url` が返ったときだけ、その URL を使う（[Stripe：Checkout Session object](https://docs.stripe.com/api/checkout/sessions/object)・[Retrieve a Checkout Session](https://docs.stripe.com/api/checkout/sessions/retrieve)。2026-12-04 に確かめた）
- 退会のときの自動更新の停止は、Stripe の契約に反映されたことを、サーバー側で確かめてから案内します（[UIM09](../../06_画面設計書/UIM09/README.md)）。反映できなかったときは、JOB12（自動更新の停止）として仕事用のキューに入れ、ワーカーでやり直します。最後の試行でも失敗したら、ワーカーが運用の Slack（`#oshi-ops`）に知らせます（[IFS03](../IFS03/README.md)）
- 受け付けるカード 5 種類は、Stripe の設定でも有効にし、特定商取引法に基づく表記の支払方法とそろえて保ちます（[業務ルール](../../04_ユーザーストーリー/業務ルール.md)）。
- カスタマーポータルは、請求書を見られるように、解約の取り消しに対応するように、Stripe 側で設定を作ります（G-01-4・G-01-5。取り消しは請求期間の終了まで。[Stripe の資料](https://docs.stripe.com/customer-management/configure-portal)）
- Stripe 側で作る設定には、次も入れる。理由：利用規約（[terms](../../13_規約原稿/terms.md)。更新時の支払いができなかった場合の条項）と特定商取引法に基づく表記（[commerce](../../13_規約原稿/commerce.md)）で、そう約束しているため（[業務ルール：支払いに失敗したとき](../../04_ユーザーストーリー/業務ルール.md)）
  - 支払いの再試行は、2 週間以内に最大 8 回にする
  - 再試行がすべて失敗したら、契約を取り消す
  - 顧客ポータルでの解約は、請求期間の終わりにする（すぐには終わらせない）
- 月末に加入したときの更新日は、Stripe の決まりに従います。各月の最終日に更新されます（例：1 月 31 日に加入すると、2 月 28 日（うるう年は 29 日）、3 月 31 日、4 月 30 日）。起点は UTC で扱われます（[Stripe：請求サイクル](https://docs.stripe.com/billing/subscriptions/billing-cycle)）。画面の文言は [UIS38](../../06_画面設計書/UIS38/README.md) に書きます
- リクエスト・応答の項目の細部は、Stripe の公式文書で確かめて、コードを書くときに決めます

### API の版

- API の版は、stripe-go の版に合わせて固定します。Webhook の受け口（[IFR01](../IFR01/README.md)）も、同じ版で作ります（[Stripe：API の版](https://docs.stripe.com/api/versioning)）

## 呼ぶ側

- Gin の API（API82・API85・API86・API90・API94・API95）と、IFR01 の Webhook のハンドラー
- 利用者の操作の途中は、Gin が同期で呼びます
- API82 の自動更新の停止が失敗したときのやり直しだけは、ワーカー（JOB12）が呼びます。JOB の中身は [10_バッチ設計書](../../10_バッチ設計書/) に書きます

## エラーとリトライ

- 利用者の操作の途中で Stripe が答えない・失敗したときは、API は 503 と、エラーの名前 `payment_provider_unavailable` を返す
- API82 の自動更新の停止は、失敗したら JOB12 として仕事用のキューに入れてやり直す。最後の試行でも失敗したら、ワーカーが運用の Slack（`#oshi-ops`）に知らせる（[IFS03](../IFS03/README.md)）。やり直しの間隔・回数は、仕事用のキューの共通の決まり（3 回失敗したら DLQ）に従う
- 本番の NAT Gateway は 1 台です。その AZ が止まると、Stripe を呼ぶ処理は止まります

## 冪等性

- 申し込みの二重作成は、API85 が防ぐ。利用者の `t_subscription` の行をロックして 1 つずつ処理し、有効な契約があれば作らない（409 `already_subscribed`）。確認中の申し込みで、Checkout のセッションが Stripe でまだ開いているときは、新しく作らず、そのセッションの URL を返す
- 自動更新の停止は、何回呼んでも、止まった状態は同じ
- Stripe への POST のうち、次の 3 つには冪等キー（`Idempotency-Key`）を付ける
  - 顧客の作成：`customer-{利用者の公開 ID}`
  - 自動更新の停止をやり直す JOB12：`cancel-` に、Stripe の契約 ID を続けた鍵
  - Checkout のセッションの失効（API94）：`expire-` に、Checkout のセッションの ID を続けた鍵
  - 理由：顧客の作成の鍵を利用者ごとに決まる形にして、同じ利用者の顧客の二重作成を Stripe の側でも防ぐ。JOB12 にも付けるのは、同じ契約を何度止めても結果が同じになるようにするため。API94 の失効は、同じセッションを何度失効させても結果が同じになる
  - 鍵は 255 文字まで。24 時間以上たった鍵は、Stripe が消すことがある（[Stripe：冪等なリクエスト](https://docs.stripe.com/api/idempotent_requests)）
- 次の 2 つには付けない（画面の二重送信の鍵をやめたため。[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）
  - Checkout のセッションの作成（API85）：行のロックと確認中の判定で、二重に作らない
  - カスタマーポータルのセッションの作成（API86）：2 つできても困らない

## 関連

- [IFR01](../IFR01/README.md)・[IFS03](../IFS03/README.md)
- [API82](../../07_API設計書/API82/README.md)・[API84](../../07_API設計書/API84/README.md)・[API85](../../07_API設計書/API85/README.md)・[API86](../../07_API設計書/API86/README.md)・[API90](../../07_API設計書/API90/README.md)・[API94](../../07_API設計書/API94/README.md)・[API95](../../07_API設計書/API95/README.md)
- [G. 有料プラン](../../04_ユーザーストーリー/ストーリー/G_有料プラン.md)
