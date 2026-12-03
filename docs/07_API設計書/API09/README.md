# API09 アクセストークンの更新

## 処理概要

- `POST /auth/refresh`
- リフレッシュトークンで新しいアクセストークンを取る。Next.js の middleware が呼び、新しいトークンを Cookie に書く
- 参照：READMEの認証とセッション「アクセストークンの更新」「リフレッシュトークンのローテーション」

## 対応画面

- 画面の操作ではない。Next.js の middleware が、すべてのリクエストの前に呼ぶ

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API09)
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/refresh
  Gin->>Cognito: GetTokensFromRefreshToken
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- Gin は Cognito の `GetTokensFromRefreshToken` を使う（`InitiateAuth` の `REFRESH_TOKEN_AUTH` は使わない。[ADR-0002](../../12_ADR/0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)）
- 新しいリフレッシュトークンの期限は、元のトークンの残りのままで延びない
- 更新できなければ、Next.js は両方の Cookie を消して未ログインとして扱う
- middleware の手順：(1) アクセストークンの Cookie を見る。あれば何もしない。(2) なければ（期限切れで消えていれば）リフレッシュトークンの Cookie を見る。なければ未ログインとして扱う。(3) あれば、サーバー側で `lib/api` からこの API を呼ぶ。(4) 新しいアクセストークンとリフレッシュトークンを Cookie に書く。その回の処理にも新しいアクセストークンを使う。ブラウザの移動はしない。その回の処理に使うには、middleware が `NextResponse.next({ request: { headers } })` で Next.js に渡すリクエストの `cookie` ヘッダーを新しいトークンに書き換え、ブラウザには応答の `Set-Cookie` で新しい Cookie を返す
- リフレッシュトークンのローテーションを有効にする。古いトークンを使える猶予は上限の 60 秒（`RetryGracePeriodSeconds`）。アプリクライアントの `ExplicitAuthFlows` からは `ALLOW_REFRESH_TOKEN_AUTH` を外す。更新のたびに新しいリフレッシュトークンが返り、Next.js はそれを Cookie に書き直す。Cookie の期限は元のまま延ばさない
- ブラウザが 401 を受けて更新 API を呼び、操作をやり直す仕組みは作らない。更新はリクエストの前に middleware が済ませる

## DB項目

- なし

## エラー処理

- 401 `unauthenticated`：更新できない（期限切れ・無効化済み・`RefreshTokenReuseException`）
