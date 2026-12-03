# API84 展示プラスの契約の取得

## 処理概要

- `GET /billing`
- 展示プラスの契約の状態（応答の `state`）と、有料権限の有無（応答の `is_entitled`）、次回のお支払い日などを返す。Stripe には問い合わせず、`t_subscription`（Stripe の写し）から出す
- 参照：機能一覧 G-01・G-02、UIS38・UIS40・UIS42

## 対応画面

- UIS38 展示プラス（初期表示）、UIS40 申し込み状況の確認、UIS42 契約情報の確認
- 契約の状態で表示や遷移先を振り分ける画面：サイドバー（[画面設計書](../../06_画面設計書/README.md)。`is_entitled` と `status` で「契約中」を出す）、UIS25 わたしの展示（作成開始時の振り分け）、UIS29 展示の詳細（PDF の書き出しの有料権限の確認）、UIM07 PDF 書き出しの確認（有料権限・申し込みの確認中の振り分け）、UIS31 設定（契約の状態による展示プラスの振り分け）、UIS35 退会・UIM09 退会の最終確認（契約中の人への案内）

## ビジネスロジック

- 有料権限は、Stripe からの決済の知らせをサーバーで処理した結果で決める。申し込みやポータルからブラウザが戻ったことだけでは決めない（G-02）
- 次回のお支払い日は、Stripe の契約情報の日付（`current_period_end_at`）を使う
- `is_entitled` は、有料権限があるときだけ true にする。支払い済みの期間内（`current_period_end_at` まで）で、`status` が有効なとき。`state` が何であっても、この条件で決める。サイドバーの「契約中」は `is_entitled` と `status` で決め、`state` や画面モデルでは決めない（[画面設計書：サイドバー](../../06_画面設計書/README.md#ヘッダースマホのナビゲーション)）。理由：支払いの再試行中に解約の反映の確認中になるなど、`state` だけでは有料権限の有無が決まらないため
- `state` は、次の順で最初に当てはまるものを返す。画面の「確認中」は、サーバーの列から決め、ブラウザが戻ったことだけでは決めない。`state` の値は短い名前にし、画面モデル（UIS38・UIS40・UIS42）との対応は表の「対応する画面モデル」で示す

| `state` | 対応する画面モデル | 画面の状態 | 当てはまる条件 |
| --- | --- | --- | --- |
| `checkout_pending` | `billing_checkout_pending`（UIS40） | 申し込みの確認中 | `checkout_started_at` があり、まだ有効でない。`checkout_started_at` から 24 時間以内 |
| `checkout_unconfirmed` | `billing_checkout_error`（UIS40） | 申し込みを確かめられない | `checkout_started_at` があり、まだ有効でないまま 24 時間をすぎた。「未加入」とは返さない（支払ったのに反映が失敗している人が、もう一度申し込めてしまうため）。確かめるのは [API95](../API95/README.md) |
| `cancel_sync_pending` | `billing_cancel_pending`（UIS42） | 解約の反映の確認中 | `portal_returned_at` が `stripe_synced_at` より新しい |
| `cancel_scheduled` | `plus_cancel_scheduled`（UIS38）。ポータルから戻ったときは `billing_cancel_scheduled`（UIS42） | 解約の予約を確認済み | `is_cancel_scheduled` が true |
| `active` | `plus_active`（UIS38） | 契約中 | `status` が有効で、`current_period_end_at` までの期間内 |
| `past_due` | `billing_payment_attention`（UIS38） | 支払い情報の確認が必要 | Stripe が支払いを再試行している間（`status`） |
| `ended` | `billing_canceled`（UIS38。再申し込みの案内は同じ画面の `billing_rejoin`） | 契約終了 | 上のどれでもなく、期間が終わった |
| `none` | `plus_inactive`（UIS38） | 未加入 | `t_subscription` の行がない。または `stripe_subscription_id` が NULL で、確認中（`checkout_pending`・`checkout_unconfirmed`）でもない |

- `ended` と `none` は、一度でも契約したか（`stripe_subscription_id` が残っているか）で分ける。Checkout を始めただけで支払わなかった人は `none`（[データモデル](../../08_データモデル/README.md#t_subscription)）
- `billing_portal_return`（UIS42）は、契約の状態をまだ確かめられない間の画面で、API84 の `state` ではない。取得中・取得に失敗した間に Next.js が出す

- 支払いに失敗したときは、支払い済みの期間が終わったら有料機能を止める。Stripe が再試行している間は「支払い情報の確認が必要」と出す

## DB項目

### 取得

- `t_subscription`（`status`・`stripe_subscription_id`・`current_period_end_at`・`is_cancel_scheduled`・`checkout_started_at`・`portal_returned_at`・`stripe_synced_at`。Stripe の契約が正で、これは写し）

## エラー処理

- なし
