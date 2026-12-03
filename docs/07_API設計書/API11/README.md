# API11 パスワード再設定の確定

## 処理概要

- `POST /auth/password-resets/confirm`
- 確認コードを検証して、新しいパスワードを決める
- 参照：READMEの認証とセッション「失効とログアウト」、UIS07

## 対応画面

- UIS07 新しいパスワードの設定（「パスワードを更新する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API11)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/password-resets/confirm
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: 確認コードの検証とパスワードの設定、全サインアウト
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 成功したら全セッションを失効させる：Cognito で全サインアウトし（リフレッシュトークンを無効にする）、`m_user.sessions_invalid_before`（「この時刻より前のログインは無効」の時刻）を更新する。次のリクエストから、全セッションが使えなくなる。Cognito で止めたトークンも、署名と期限だけを見る検証では期限まで通るので、DB の時刻比較が要る
- `m_user.password_login_disabled_at` が入っている利用者も断らない（断るのはログインの API（API07）だけ）。新しいパスワードを決めると、この列も空にする。メールアドレスとパスワードを解除していた人は、これでログイン方法を追加し直したことになる（確認コードが、メールアドレスの確認を兼ねる）。解除していなかった人は、もともと空なので変わらない（[ADR-0003](../../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）
- 成功しても自動ではログインさせない。UIS05 へ進める
- 呼び出し経路は、ブラウザ → Server Action → `lib/api` → Gin → Cognito。ブラウザは Cognito を直接呼ばない
- 試行は、ログインの失敗と同じ `rate_limited` で数える（API10）

## DB項目

### 取得

- `m_user`

### 更新

- `m_user.sessions_invalid_before`
- `m_user.password_login_disabled_at`（空にする）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`、`code_mismatch`（確認コードが違う）、`code_expired`（確認コードの期限が切れている）、`password_policy`（新しいパスワードが条件に合わない）
