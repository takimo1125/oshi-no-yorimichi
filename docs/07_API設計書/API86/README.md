# API86 契約管理の開始

## 処理概要

- `POST /billing/portal-sessions`
- Stripe のカスタマーポータルのセッションを作り、その URL を返す
- 参照：機能一覧 G-01、UIS41・UIS42

## 対応画面

- UIS41 契約管理の案内（「Stripeの契約管理画面へ」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API86)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /billing/portal-sessions
  Gin ->> DB : 取得・登録・更新（「DB項目」のとおり）
  Gin ->> Stripe: カスタマーポータルのセッションを作る
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- 解約・解約の予約の取り消し・カードの変更・請求書の閲覧は、すべてポータル側で行う
- ポータルのセッションは、呼ぶたびに新しく作る。二度押し・送り直しで 2 つできても困らない（[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）
- ポータルから戻っただけでは、変更や解約が済んだとはみなさない。UIS42 で契約の状態を確かめ直す
- ポータルから戻った時刻は、[API90](../API90/README.md) が `t_subscription.portal_returned_at` に入れる。API84 は、これが `stripe_synced_at`（最後に Stripe の契約を取り直して反映した時刻。Webhook・API90・API95 が入れる）より新しい間、「解約の反映の確認中」を返す
- 成功は 200 で、ポータルの URL を返す。理由：POST だが、このサービスの DB に新しい資源は作らず（Stripe のポータルのセッションを作るだけ）、[作成・更新の応答](../README.md#作成更新の応答)の「作成が 201」に当たらないため

## DB項目

### 取得

- `t_subscription`（契約の状態・`stripe_customer_id`）

## エラー処理

- 503 `payment_provider_unavailable`：Stripe が答えない・失敗した（ポータルのセッションの作成）
