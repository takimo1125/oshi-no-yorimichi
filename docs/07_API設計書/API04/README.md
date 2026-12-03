# API04 Googleでの新規登録の完了

## 処理概要

- `POST /auth/signups/google/complete`
- Google で登録する人の登録を完了し、ログインした状態にする
- 参照：READMEの認証とセッション「Google での新規登録」、UIS03

## 対応画面

- UIS03 Google連携後の登録情報の入力（「登録を完了する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API04)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/signups/google/complete
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: AdminDeleteUser / AdminCreateUser / AdminSetUserPassword
  Gin->>Cognito: AdminLinkProviderForUser / AdminInitiateAuth
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- Gin は次の順に行う（冪等にする）：同じメールアドレスで確認コード待ちのメール登録があれば取り消す（Cognito のパスワードの利用者と、`registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）を消す。外部キーが `ON DELETE CASCADE` ではないので、`t_user_legal_consent`・`m_user_profile` を先に、`m_user` を最後に消す。順は [BAT07](../../10_バッチ設計書/BAT07/README.md#処理の流れ)と同じ） → フェデレーションの利用者を消す → `AdminCreateUser` でパスワードの利用者を作る → `AdminSetUserPassword`（Permanent） → `AdminLinkProviderForUser` で Google を結び付ける → `AdminInitiateAuth` でトークンを取る → `m_user` と `m_user_profile` の行を作る
- 確認コード待ちのメール登録の取り消しは、Google から戻った時点（API06）ではなく、ここ（UIS03 で「登録を完了する」を押した時点）で行う（[認証とセッション：Google での新規登録](../README.md#google-での新規登録)）
- Google がメールアドレスを確認済みなら、この時点で `registration_completed_at` を入れる。確認済みでなければ、確認コードの入力が済んだら入れる（検証は API02）
- `username_taken` の判定では、この登録で取り消す確認コード待ちの行を除く
- `AdminCreateUser` で作るパスワードの利用者の Username は、ランダムな UUID にする（[インフラ設計：Cognito](../../11_インフラ設計/README.md#cognito)）。招待メールは送らない。Google がメールアドレスを確認済みなら、`email_verified` を true にする
- 表示名は任意で、30 文字まで。空のときは、`m_user_profile.display_name` を空の文字列にする（ユーザー名を表示する。[データモデル：m_user_profile](../../08_データモデル/README.md#m_user_profile)）
- 登録の途中の Cookie `__Host-signup_ticket`（1 時間）が切れたあとは登録せず、401 `signup_ticket_expired` を返す。画面は UIS02（新規登録）へ `google_error=1` で戻す。始めた画面は、この時点では分からない（始めた画面を持つ `__Host-google_oauth` は、Google から戻った時点で消えている）ので、UIS02 に戻す（[認証とセッション：完了までの Google の情報の置き方](../README.md#完了までの-google-の情報の置き方)）
- 置き方：Cookie `__Host-signup_ticket` に入れるのは、Cognito が作ったフェデレーションの利用者のアクセストークンだけ。ID トークンなど Google の情報そのものは入れない。Cookie は HttpOnly・Path=`/`・Secure・SameSite=Lax で、有効期限はアクセストークンと同じ 1 時間（[認証とセッション：完了までの Google の情報の置き方](../README.md#完了までの-google-の情報の置き方)）
- UIS03 の表示（伏せたメールアドレス。[API93](../API93/README.md)）と「登録を完了する」（この API）では、Next.js がこのトークンを、専用のヘッダー `x-signup-ticket` で Gin に渡す（`Authorization` は使わない。通常のログインの確かめは通さない。確かめに失敗したら、すべて 401 `signup_ticket_expired`）。Gin は、トークンの署名を Cognito の公開鍵で検証し、有効期限・発行元・アプリクライアント・用途（`access`）も確かめたうえで、`username` クレーム（`Google_<Google の sub>`）から Google の `sub` を取る。メールアドレスと Google が確認済みとしたかどうかは、その利用者名で Cognito の `AdminGetUser` を呼んで取る
- 登録を完了したら、Next.js は `__Host-signup_ticket` を消す。フェデレーションの利用者が消えたあとは、Gin が `AdminGetUser` で利用者が残っていないことを見て断るので、同じトークンはもう使えない

## DB項目

### 登録

- `m_user`
- `m_user_profile`
- `t_user_legal_consent`（2 行、`consent_source_type` は `signup_google`（Google での新規登録）。[ENUM01](../../08_データモデル/区分値/ENUM01/README.md)）

### 更新

- `t_user_legal_consent`・`m_user_profile`・`m_user`（同じメールアドレスの、`registration_completed_at` が NULL の `m_user` の行と、その `m_user_profile`・`t_user_legal_consent` の行を、この順に消す。確認コード待ちのメール登録の取り消し）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`（未入力）、`invalid_format`（ユーザー名の長さと文字種の違反）、`too_long`（表示名が 30 文字を超える）、`username_taken`（ユーザー名がすでに使われている。大文字と小文字を区別せずに比べる）、`password_policy`（パスワードの条件に合わない）のうち当てはまるもの
- 401 `signup_ticket_expired`：登録の途中のトークン（`__Host-signup_ticket`）が切れている・検証できない。画面は、この名前のとき、UIS02（新規登録）へ `google_error=1` で戻し、UIS02 の `google_error=1` の表示にする。ほかの 401 `unauthenticated` とは分ける（[認証とセッション：完了までの Google の情報の置き方](../README.md#完了までの-google-の情報の置き方)）
