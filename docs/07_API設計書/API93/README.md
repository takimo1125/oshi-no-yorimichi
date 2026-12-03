# API93 登録の途中の情報の取得

## 処理概要

- `GET /auth/signup-ticket`
- Google での新規登録の途中の人について、UIS03 の表示に要るもの（伏せたメールアドレス）を返す（[認証とセッション：完了までの Google の情報の置き方](../README.md#完了までの-google-の情報の置き方)）
- 登録の途中の情報は、Cookie `__Host-signup_ticket` に入っているトークンから取る。Next.js が、そのトークンを専用のヘッダー `x-signup-ticket` に載せて渡す（`Authorization` は使わない。認証の情報はヘッダーに置く決まり（READMEの「APIの約束」）は守る）。ログイン中のアクセストークンではない
- 参照：READMEの認証とセッション「Google での新規登録」「完了までの Google の情報の置き方」、UIS03

## 対応画面

- UIS03 Google連携後の登録情報の入力（初期表示）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API93)
  participant Cognito as Cognito
  U ->> Next : UIS03 を開く
  Next ->> Gin : GET /auth/signup-ticket
  Gin ->> Cognito: AdminGetUser
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- Gin は、API04 と同じ順で `x-signup-ticket` のトークンを確かめる。通常のログインの確かめ（Cognito のトークンの検証・利用者の状態の確かめ）は通さない。署名を Cognito の公開鍵で検証し、有効期限・発行元・アプリクライアント・用途（`access`）も確かめる。そのうえで、`username` クレーム（`Google_<Google の sub>`）からその利用者名を取り、`AdminGetUser` で、メールアドレスを取る（READMEの認証とセッション「完了までの Google の情報の置き方」の 3・4）
- 返すのは、メールアドレスを一部伏せた文字列だけ。メールアドレスそのものは返さない。伏せ方は次のとおり。@ より前が 8 文字以上なら先頭 4 文字、7 文字以下なら半分（切り捨て。最低 1 文字）を残し、残りを `***` にする。@ より後ろ（ドメイン）はそのまま残す。例：`yorimichi@gmail.com` は `yori***@gmail.com`、`abc@example.com` は `a***@example.com`
- UIS03 の表示の時点でトークンの期限が切れていたとき・検証できないときは、「登録を完了する」のとき（API04）と同じに扱う。401 `signup_ticket_expired` を返し、画面は UIS02（新規登録）へ `google_error=1` で戻す
- この API は、何も書き換えない。Cognito の利用者・Cookie・DB を変えない。Cookie `__Host-signup_ticket` は、この API では消さない（登録を完了したときに消す。API04）

## DB項目

- なし

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| masked_email | Cognito の `AdminGetUser` で取ったメールアドレスを、Gin が一部伏せたもの | DB の列ではない。UIS03 の「連携した Google アカウントのメールアドレス」の表示（変更不可）に使う |

## エラー処理

- 401 `signup_ticket_expired`：登録の途中のトークン（`__Host-signup_ticket`）が切れている・検証できない。画面は、この名前のとき、UIS02（新規登録）へ `google_error=1` で戻す。ほかの 401 `unauthenticated` とは分ける（API04 と同じ）
