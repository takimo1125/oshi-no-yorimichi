# API10 パスワード再設定の依頼

## 処理概要

- `POST /auth/password-resets`
- パスワード再設定の確認コードを送る
- 参照：READMEの認証とセッション、UIS06・UIS07

## 対応画面

- UIS06 パスワード再設定の依頼（「確認コードを送る」）、UIS07 新しいパスワードの設定（「確認コードを送り直す」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API10)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/password-resets
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: パスワード再設定の確認コードを送る
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 登録済みかどうか・メールが届いたかどうかで表示を変えない
- `m_user.password_login_disabled_at` が入っている利用者にも、確認コードを送る（断るのはログインの API（API07）だけ。[ADR-0003](../../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）
- ログイン中の利用者が UIS53 から呼ぶときも、ログアウト中と同じ処理にする（認証は要らない。ログイン中かどうかを見ない）
- 呼び出し経路は、ブラウザ → Server Action → `lib/api` → Gin → Cognito。ブラウザは Cognito を直接呼ばない
- 試行は、ログインの失敗と同じ `rate_limited` で数える（送り元の IP ごと。15 分に 10 回まで、11 回目から 429 `rate_limited` を `Retry-After` 付きで返す。数えるのは Redis で、Redis に届かないときは制限せずに通す）

## DB項目

### 取得

- `m_user`（登録済みかどうか）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`（メールアドレスが空）、`invalid_format`（メールアドレスの形が違う・254 文字を超える）
