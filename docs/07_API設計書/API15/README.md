# API15 ログイン方法の解除

## 処理概要

- `DELETE /auth/methods/{provider}`
- ログイン方法を 1 つ解除する
- 参照：READMEの認証とセッション「ログイン方法の追加・解除」、UIS53・UIM14

## 対応画面

- UIM14 ログイン方法の解除の確認（「解除する」）。`provider` は `google` か `email`

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API15)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: DELETE /auth/methods/{provider}
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: AdminDisableProviderForUser（provider=google のとき）
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 解除したあとも使える方法が最低 1 つ残る場合だけ解除できる。サーバー側でも確かめる
- 直近 10 分以内のログインが要る（Google の解除も、メールアドレスとパスワードの解除も同じ。[ADR-0003](../../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）。10 分より古ければ、先に UIS05（`login_required`）でログインし直してもらう。UIS53 の Google の追加も同じ。メールアドレスとパスワードの追加は求めない（確認コードで本人を確かめる。UIS53 の 5）
- Google の解除は Cognito の `AdminDisableProviderForUser` を呼ぶ
- メールアドレスとパスワードの解除は、Cognito の利用者を消せないため、(1) Cognito のパスワードを、誰も知らないランダムな値に変える。(2) `m_user.password_login_disabled_at` に、解除した時刻を入れる。(3) ログイン API（API07）は、この列を見て、登録していないメールアドレスと同じ 401 `invalid_credentials` で断る。パスワード再設定（API10・API11）は、この列が入っていても断らず、API11 が成功したときにこの列を空にする（追加し直す方法）

## DB項目

### 取得

- `m_user`

### 更新

- `m_user.password_login_disabled_at`（`provider=email` のとき）

## エラー処理

- 403 `reauthentication_required`：直近 10 分以内のログインがない。Next.js は UIS05（`login_required`）へ戻す
- 409 `last_auth_method`：解除すると使えるログイン方法がなくなる（画面は「最後の 1 つなので解除できません」）
