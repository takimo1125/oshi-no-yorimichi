# API85 展示プラスの申し込みの開始

## 処理概要

- `POST /billing/checkout-sessions`
- Stripe Checkout のセッションを作り、その URL を返す。確認中の申し込みのセッションがまだ開いているときは、新しく作らず、そのセッションの URL を返す
- 参照：機能一覧 G-01、UIS39・UIS40

## 対応画面

- UIS39 展示プラスの申し込み内容の確認（「同意して申し込む」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API85)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /billing/checkout-sessions
  Gin ->> DB : 利用者の t_subscription の行を作り（なければ）、ロックして取得する
  alt 確認中の申し込み（checkout_pending）がある
    Gin ->> Stripe: 前の Checkout のセッションを取得する
    Stripe -->> Gin : status と url
    Gin -->> Next : status が open なら、そのセッションの URL を返す
  else 確認中の申し込みがない
    Gin ->> Stripe: Customer がなければ作る
    Gin ->> DB : stripe_customer_id を保存する
    Gin ->> Stripe: Checkout のセッションを作る
    Gin ->> DB : stripe_checkout_session_id・checkout_started_at を保存する
    Gin -->> Next : 新しいセッションの URL を返す
  end
  Next -->> U : 表示
```

## ビジネスロジック

- 最初に、利用者の `t_subscription` の行をロックして、1 つずつ処理する（`SELECT ... FOR UPDATE`）。行がまだなければ、先に作ってからロックする（`user_id` だけを入れて作り、`status` などは NULL。`user_id` の一意制約があるので、同時に届いた依頼が行を 2 つ作ることはなく、あとから来た依頼は先の依頼が終わるまで待つ）。ロックはトランザクションの終わりまで持ち、Stripe を呼んでいる間も持つ。理由：同時に届いた 2 つの依頼（二度押し・送り直し）が、どちらも「確認中の申し込みなし」と判断して、Checkout のセッションを 2 つ作らないようにするため。二重送信の鍵をやめたので（[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）、いままで鍵が担っていた「エラーを見せずに同じ Checkout へ進ませる」役目を、この行のロックと次の判定で担う
- ロックしたあと、行の状態（API84 の `state`）で、次のように分ける
  - 有効な契約がある：作らない（409 `already_subscribed`）
  - `checkout_unconfirmed`（24 時間をすぎても確かめられない申し込み）：作らない（409 `already_subscribed`）。確かめるのは [API95](../API95/README.md)
  - `checkout_pending`（Checkout のセッションを作ってまだ終わっていない。`checkout_started_at` から 24 時間以内）：`stripe_checkout_session_id` のセッションを Stripe から取得する（[IFS01](../../09_IF設計書/IFS01/README.md)）。Stripe で `status` が `open` で、`url` が返ってきたときは、新しく作らず、その `url` を返して同じ Checkout へ進ませる。`checkout_started_at` と `stripe_checkout_session_id` は変えない。`open` でない（`complete`・`expired`）、または `url` が返らないときは、作らない（409 `already_subscribed`。理由：開いていないセッションへは進ませられず、`checkout_pending` のうちに新しく作ると二重の申し込みになりうるため。確かめるのは [API94](../API94/README.md)・[API95](../API95/README.md)）。取得できない（Stripe が答えない・失敗した）ときは、作らず 503 `payment_provider_unavailable`
  - 上のどれでもない（確認中の申し込みも有効な契約もない）：次の Customer の作成と Checkout のセッションの作成に進む
- プライバシーポリシーの現在の版への同意を、`t_user_legal_consent` に `consent_source_type` = `plus_checkout` で残す。Checkout のセッションを作る前に、同じ版・同じ経路の行がなければ足す。理由：プライバシーポリシーが、申込みの画面で外国にある第三者（Stripe）への提供の同意を得ると約束しているため（[ADR-0022](../../12_ADR/0022-AWSは個人データの提供に当たらないとしStripeには申し込みで同意を得る.md)）
- Stripe の Customer がまだなければ、先に作り、`t_subscription.stripe_customer_id` に保存する。そのあとで、Checkout のセッションに `customer` と `client_reference_id`（利用者の公開 ID）を渡す。利用者と Customer は 1 対 1 で、Webhook は Customer の ID で利用者を引く（[IFS01](../../09_IF設計書/IFS01/README.md)）
- 顧客を作るときに渡すのは、利用者の公開 ID だけ。メールアドレスやユーザー名は渡さない。メールアドレスとカード情報は、利用者が Checkout で Stripe に直接入力する（[ADR-0022](../../12_ADR/0022-AWSは個人データの提供に当たらないとしStripeには申し込みで同意を得る.md)）
- Customer の作成には、利用者ごとに決まる冪等キー（例：`customer-{利用者の公開 ID}`）を付ける。Checkout のセッションの作成には冪等キーを付けない。理由：二重に作らないのは、上の行のロックと確認中の判定で守るため（[IFS01](../../09_IF設計書/IFS01/README.md#冪等性)）
- Checkout のセッションを作ったら、`t_subscription.stripe_checkout_session_id` にそのセッションの ID を、`checkout_started_at` に今の時刻を入れる。Webhook で契約が有効になったら `checkout_started_at` を NULL に戻す
- 中断して戻った人が申し込み直せるのは、[API94](../API94/README.md) が前のセッションを失効させて `checkout_started_at` を NULL に戻したあと
- 画面の二度押しは、画面が保存中のボタンを押せなくして防ぐ。通信の送り直しも、上の判定で、同じ Checkout へ進ませる
- カードの入力は Stripe の画面で行う。自サービスには作らない
- Stripe から戻ったら、結果にかかわらず UIS40 を出す。戻り先の `result` は表示の手がかりにだけ使い、契約の判定には使わない
- 成功は 200 で、Checkout の URL を返す。理由：POST だが、このサービスの DB に新しい資源は作らず（Stripe の Checkout のセッションを作るだけ）、[作成・更新の応答](../README.md#作成更新の応答)の「作成が 201」に当たらないため

## DB項目

### 取得

- `t_subscription`（契約の状態。利用者の行を `FOR UPDATE` でロックして取る）

### 登録

- `t_user_legal_consent`（プライバシーポリシーの現在の版、`consent_source_type` は `plus_checkout`（展示プラスの申し込み）。同じ版・同じ経路の行がなければ足す。[ENUM01](../../08_データモデル/区分値/ENUM01/README.md)）
- `t_subscription`（行がなければ、`user_id` だけを入れて作る。`status` は NULL にする。Stripe に契約ができるまで、写すものがないため。[データモデル：t_subscription](../../08_データモデル/README.md#t_subscription)）

### 更新

- `t_subscription.stripe_customer_id`（Customer がなければ作って保存する）
- `t_subscription.stripe_checkout_session_id`
- `t_subscription.checkout_started_at`

## エラー処理

- 409 `already_subscribed`：すでに有効な契約がある。確認中の申し込みで、同じ Checkout に進ませられない（セッションが開いていない・URL が返らない）。確かめられない申し込み（`checkout_unconfirmed`）がある
- 503 `payment_provider_unavailable`：Stripe が答えない・失敗した（確認中のセッションの取得・Customer の作成・Checkout のセッションの作成）
