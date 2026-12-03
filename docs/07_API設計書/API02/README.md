# API02 メール登録の確認コードの検証

## 処理概要

- `POST /auth/signups/email/confirm`
- 確認コードを検証して登録を完了し、ログインした状態にする
- 参照：READMEの認証とセッション「登録の途中」、UIS04

## 対応画面

- UIS04 メールアドレスで新規登録（`signup_email_confirm`、「登録を完了する」）、UIS03（Googleがメールを確認済みとしていない場合の確認コード入力）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API02)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/signups/email/confirm
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: ConfirmSignUp
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 確認コードの有効時間は Cognito の既定の 24 時間
- 成功したら `m_user.registration_completed_at` に時刻を入れる
- 呼び出し経路は、ブラウザ → Server Action → `lib/api` → Gin → Cognito の `ConfirmSignUp`
- Google 登録で Google がメールアドレスを確認済みとしていない場合も、この確認コードの入力が済んだ時点で `registration_completed_at` を入れる。検証には `ConfirmSignUp` を使う。前提：`ConfirmSignUp` が、`AdminCreateUser` で作った利用者にも通ること。通らなければ、属性の確認（`VerifyUserAttribute` 系）に切り替える（[認証とセッション：Google での新規登録](../README.md#google-での新規登録)）
- `registration_completed_at` が NULL の利用者は、ログインしても通常の画面を使わせない。確認コード待ちのままログインした場合は UIS04 の `signup_email_confirm` へ案内される（案内側の処理は API07・API03）

## DB項目

### 取得

- `m_user`（`registration_completed_at` が NULL の行）

### 更新

- `m_user.registration_completed_at`

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`、`code_mismatch`（確認コードが違う）、`code_expired`（確認コードの期限が切れている。送り直してもらう）
- 429 `rate_limited`：レート制限を超えた。`Retry-After` ヘッダーを付ける
