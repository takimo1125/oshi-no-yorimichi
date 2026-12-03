# API94 申し込みの中断の反映

## 処理概要

- `POST /billing/checkout-expirations`
- Checkout を中断して戻った人の、前の Checkout のセッションを Stripe に失効させ、失効できたら申し込みの確認中を解く。契約の状態を [API84](../API84/README.md) と同じ形で返す
- 参照：機能一覧 G-01・G-02、UIS40

## 対応画面

- UIS40 申し込み状況の確認（`result=canceled` で開いたとき、初期表示で Next.js が呼ぶ）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API94)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /billing/checkout-expirations
  Gin ->> DB : stripe_checkout_session_id を取得する
  Gin ->> Stripe : 前の Checkout のセッションを失効させる
  Gin ->> DB : checkout_started_at を NULL に戻す
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- UIS40 を `result=canceled` で開いたときに、Next.js が呼ぶ。`result` は呼ぶきっかけにだけ使い、契約の判定には使わない
- `t_subscription.stripe_checkout_session_id` のセッションを、Stripe に失効させる（[IFS01](../../09_IF設計書/IFS01/README.md)）。失効できたら、`checkout_started_at` を NULL に戻す。理由：[ADR-0025](../../12_ADR/0025-Webhookが届かない場面ではAPIからStripeに確かめる.md)。Stripe の答え（失効できたか）で決め、ブラウザが戻ったことだけでは決めない
- 支払いが済んでいて失効できないときは、`checkout_started_at` を変えず、確認中（UIS40 の `billing_checkout_pending`）のまま Webhook を待つ
- 失効したセッションでは支払えない。中断した人は、そのまま UIS38 から申し込み直せる
- 応答の契約の状態（`state`）は、[API84](../API84/README.md) と同じ形で返す
- 呼び直しても、結果は同じ。すでに `checkout_started_at` が NULL のときは、Stripe を呼ばず、状態だけを返す
- 成功は 200 で、契約の状態を返す。理由：POST だが、新しい資源は作らず既存の `t_subscription` を更新するだけで、[作成・更新の応答](../README.md#作成更新の応答)の「更新が 200」に当たるため

## DB項目

### 取得

- `t_subscription`（`stripe_checkout_session_id`・`checkout_started_at` と、状態を決める列）

### 更新

- `t_subscription.checkout_started_at`（失効できたとき NULL に戻す）

## エラー処理

- 404：契約の行（`t_subscription`）がない
- 503 `payment_provider_unavailable`：Stripe が答えない・失敗した（セッションの失効）。`checkout_started_at` は変えず、画面は API84 の状態で出し分ける
