# API90 顧客ポータルから戻ったことの記録

## 処理概要

- `POST /billing/portal-returns`
- 顧客ポータルから戻ったことを、`t_subscription.portal_returned_at` に今の時刻で記録し、Stripe から契約を取り直して反映したうえで、契約の状態を [API84](../API84/README.md) と同じ形で返す
- 参照：機能一覧 G-01・G-02、UIS42

## 対応画面

- UIS42 契約情報の確認（初期表示で Next.js が呼ぶ）。「状況を確認する」は、記録せずに [API84](../API84/README.md) で取得し直す

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API90)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /billing/portal-returns
  Gin ->> DB : portal_returned_at を記録する
  Gin ->> Stripe : 最新の契約を取り直す
  Gin ->> DB : 取り直した契約で上書きする
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- UIS42（`billing_portal_return`）を開いたときに、Next.js が呼ぶ
- `portal_returned_at` に、今の時刻を入れる。時刻は [APIの約束](../README.md#api-の約束) のとおり、日本時間（`+09:00`）で扱う
- 記録のあと、Stripe から最新の契約を取り直して `t_subscription` を上書きし、`stripe_synced_at` を新しくする。処理は Webhook の反映と同じ（[IFR01](../../09_IF設計書/IFR01/README.md#反映の中身) の 4・5。利用者は呼んだ本人の行で決める）。何も変えずに戻った人は `portal_returned_at` より `stripe_synced_at` が新しくなるので、すぐ UIS38 へ移れる。理由：何も変えずに戻ったときやカードを変えただけのときは、Webhook が届かないことがあり、解約の反映の確認中が終わらないため
- Stripe が答えないときは、503 `payment_provider_unavailable` を返す。`portal_returned_at` の記録は残し、画面は `billing_portal_return`（まだ確かめられない）を出す
- 応答の契約の状態（`state`）は、[API84](../API84/README.md) と同じ形で返す。`portal_returned_at` が `stripe_synced_at` より新しい間は `cancel_sync_pending` になる
- ポータルから戻っただけでは、変更や解約が済んだとはみなさない。有料権限は、サーバーが Stripe から取り直した契約で決める（G-02）。理由：[ADR-0025](../../12_ADR/0025-Webhookが届かない場面ではAPIからStripeに確かめる.md)
- 呼び直しても、記録の時刻が新しくなり、契約を取り直すだけで、解約や申し込みは作らない
- 成功は 200 で、契約の状態を返す。理由：POST だが、新しい資源は作らず既存の `t_subscription` を更新するだけで、[作成・更新の応答](../README.md#作成更新の応答)の「更新が 200」に当たるため

## DB項目

### 取得

- `t_subscription`（`stripe_customer_id`・`status`・`stripe_subscription_id`・`current_period_end_at`・`is_cancel_scheduled`・`checkout_started_at`・`stripe_synced_at`）

### 更新

- `t_subscription.portal_returned_at`（今の時刻）
- `t_subscription` の契約の列（Stripe から取り直した値。列は [IFR01](../../09_IF設計書/IFR01/README.md#反映の中身) の表のとおり）

## エラー処理

- 404：契約の行（`t_subscription`）がない
- 503 `payment_provider_unavailable`：Stripe が答えない・失敗した（契約の取り直し）
