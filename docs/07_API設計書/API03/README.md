# API03 メール登録の確認コードの再送

## 処理概要

- `POST /auth/signups/email/resend`
- 確認コードを送り直す
- 参照：READMEの認証とセッション「登録の途中」、UIS04

## 対応画面

- UIS04 メールアドレスで新規登録（「確認コードを送り直す」）、UIS05 ログイン（未確認のままログインした人の案内）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API03)
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/signups/email/resend
  Gin->>Cognito: ResendConfirmationCode
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 登録済みかどうかで表示を変えない
- Gin が Cognito の `ResendConfirmationCode` を呼ぶ
- ログイン時に未確認だった人（Cognito の `UserNotConfirmedException`）は、Gin がこれを UIS04 の `signup_email_confirm` への案内に読み替え、開いたときにこの API で送り直す
- 確認コードの有効時間は Cognito の既定の 24 時間。期限が切れたら、この API で送り直してもらう

## DB項目

- なし

## エラー処理

- 429 `rate_limited`：レート制限を超えた。`Retry-After` ヘッダーを付ける
