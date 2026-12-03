# API95 申し込みの状況の確認

## 処理概要

- `POST /billing/checkout-confirmations`
- 申し込みから 24 時間をすぎても契約が有効にならない人（API84 の `checkout_unconfirmed`）の前の Checkout のセッションを Stripe から取り直し、状態に合わせて `t_subscription` を直す。契約の状態を [API84](../API84/README.md) と同じ形で返す
- 参照：機能一覧 G-01・G-02、UIS40

## 対応画面

- UIS40 申し込み状況の確認（`billing_checkout_error` の「状況を確認する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API95)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /billing/checkout-confirmations
  Gin ->> DB : stripe_checkout_session_id を取得する
  Gin ->> Stripe : 前の Checkout のセッションを取り直す
  Gin ->> DB : 状態に合わせて更新する
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- 新しい申し込みや決済は作らない
- `t_subscription.stripe_checkout_session_id` のセッションを、Stripe から取り直す（[IFS01](../../09_IF設計書/IFS01/README.md)）。取り直した結果で、次のように分ける
  - セッションが失効している：`checkout_started_at` を NULL に戻す。申し込みが成立しておらず、有効な契約もないので、UIS39 へ移れる
  - 支払いが済んでいる：Stripe から最新の契約を取り直して `t_subscription` を上書きし、`stripe_synced_at` を新しくする。処理は Webhook の反映と同じ（[IFR01](../../09_IF設計書/IFR01/README.md#反映の中身) の 4・5）。契約が有効になれば、`checkout_started_at` が NULL に戻り、UIS40 は成功を出す
- 理由：[ADR-0025](../../12_ADR/0025-Webhookが届かない場面ではAPIからStripeに確かめる.md)。24 時間をすぎても有効にならないのは、画面を閉じて戻らなかった人と、支払ったのに Webhook の反映が失敗し続けている人がいる。確かめられないうちは「未加入」と言い切らず、確かめるときは Stripe の答えで決める
- 応答の契約の状態（`state`）は、[API84](../API84/README.md) と同じ形で返す
- 呼び直しても、結果は同じ
- 成功は 200 で、契約の状態を返す。理由：POST だが、新しい資源は作らず既存の `t_subscription` を更新するだけで、[作成・更新の応答](../README.md#作成更新の応答)の「更新が 200」に当たるため

## DB項目

### 取得

- `t_subscription`（`stripe_checkout_session_id`・`checkout_started_at` と、状態を決める列）

### 更新

- `t_subscription.checkout_started_at`（失効していたとき NULL に戻す）
- `t_subscription` の契約の列（支払いが済んでいたとき、Stripe から取り直した値。列は [IFR01](../../09_IF設計書/IFR01/README.md#反映の中身) の表のとおり）

## エラー処理

- 404：契約の行（`t_subscription`）がない
- 503 `payment_provider_unavailable`：Stripe が答えない・失敗した（セッションの取り直し・契約の取り直し）。`checkout_started_at` は変えず、確かめられないまま（`billing_checkout_error`）にする
