# API82 退会の受付

## 処理概要

- `POST /withdrawal`
- 退会を受け付ける
- 参照：機能一覧 A-04、UIS35・UIM09

## 対応画面

- UIM09 退会の最終確認（「退会する」）。UIS35 退会から開く

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API82)
  participant DB as DB
  participant Stripe as Stripe
  U ->> Next : 操作
  Next ->> Gin : POST /withdrawal
  Gin ->> DB : 取得・登録・更新（「DB項目」のとおり）
  Gin ->> Stripe: 次回の自動更新を止める
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- 受け付けたらすぐに、ほかの人から見えなくする。記録・展示・プロフィールの公開範囲は書き換えずに持つ
- 応答は 201 で、本文はない（退会を読む GET はない。[作成・更新の応答](../README.md#作成更新の応答)）
- 展示プラスの次回の自動更新を止める。自動更新の停止は、Stripe の契約に反映されたことをサーバー側で確かめる。反映できなかった（Stripe が答えない・失敗した）場合は、新しい JOB「自動更新の停止」（JOB12）を仕事用のキューに入れて、やり直させる。最後の試行でも失敗したら、ワーカーが運用の Slack（`#oshi-ops`）に知らせる（[IFS01](../../09_IF設計書/IFS01/README.md)）
- Stripe が答えない・失敗したときも、退会の受付は失敗させず 201 を返す。自動更新の停止は JOB12 がやり直す。画面は、反映を確かめるまで停止済みとは案内しない（[UIM09](../../06_画面設計書/UIM09/README.md)）。そのため、この API は 503 `payment_provider_unavailable` を返さない。Stripe の障害で退会を止めないためで、退会はいつでもできるべきであり、外のサービスの都合で断らない
- 受け付けたあとは、退会の取り消しだけができる
- 201 を返したあとの、受け付けたブラウザのセッションは、Server Action がログアウト（[API08](../API08/README.md)）と同じ手順で、リフレッシュトークンを無効にして Cookie を消し、UIS37 へ移す。この API 自身は Cognito を呼ばない。ほかのブラウザのセッションは残る（[認証とセッション：失効とログアウト](../README.md#失効とログアウト)）
- その人の書き出し（`t_export`）すべてのうち、`revoked_at` が NULL のものに、今の時刻を入れて取り出せなくする。ファイルは `exports/{利用者の public_id}/` の下をまとめて消す。理由：退会を受け付けたあとは、7 日を待たずに取り出せなくするため（[インフラ設計：書き出した画像と PDF](../../11_インフラ設計/README.md)）
- データは、退会から 1 か月たったあとに定期処理（I-05）が消す

## DB項目

### 取得

- `m_user`
- `t_subscription`（自動更新の停止）
- `t_export`（その人の書き出し）

### 更新

- `m_user.withdrawal_requested_at`
- `t_export.revoked_at`
- `t_subscription`（`is_cancel_scheduled` など、Stripe の契約への反映を受けた値。反映は Webhook でも受ける）

## エラー処理

- なし
