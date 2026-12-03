# API13 ログイン方法の一覧の取得

## 処理概要

- `GET /auth/methods`
- 本人のログイン方法（メールアドレスとパスワード／Google）と、それぞれの状態を返す
- 参照：READMEの認証とセッション「ログイン方法の追加・解除」、UIS53

## 対応画面

- UIS53 ログイン方法（初期表示）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API13)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: GET /auth/methods
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: 連携しているログイン方法を確かめる
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 解除すると方法が残らない場合は、画面で「解除する」を押せなくする。サーバー側でも同じ条件を確かめるのは解除の API（API15）
- 土台はパスワードの利用者（Cognito のネイティブユーザー）で、Google はそこに `AdminLinkProviderForUser` で結び付ける。どちらでログインしても同じ `sub` になる。メールアドレスとパスワードの状態は `m_user.password_login_disabled_at` で表し（追加し直すのは、パスワード再設定の API11）、Google の結び付きの状態は Cognito 側で持つ

## DB項目

### 取得

- `m_user`（`password_login_disabled_at`）

## エラー処理

- なし
