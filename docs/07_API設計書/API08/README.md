# API08 ログアウト

## 処理概要

- `POST /auth/logout`
- いまのブラウザのセッションを終わらせる。Next.js がリフレッシュトークンを渡し、Gin が Cognito に無効化を頼む。そのあと Next.js が Cookie を消す
- 参照：READMEの認証とセッション「失効とログアウト」

## 対応画面

- UIS08 規約の再同意（「ログアウト」）、UIS51 退会の取消し（「ログアウト」）、アカウントメニュー（通常のログアウト）。退会を受け付けたあと（UIM09。API82 が 201 を返したあと）も、Server Action が同じ手順で呼ぶ

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API08)
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/logout
  Gin->>Cognito: RevokeToken（リフレッシュトークンを無効にする）
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- DB には何もしない
- 手順：Server Action がリフレッシュトークンの Cookie を読み、Gin 経由で Cognito に無効化を頼む（Gin がクライアントシークレットを付けて `RevokeToken` を呼ぶ）。そのあと Cookie を消す。Server Action と Route Handler では、その場で Cookie を消す
- 無効化に失敗しても（Cognito のエラー、期限切れ・無効化済みのトークン、Cookie がない）、Cookie は消して 204 を返す。失敗は Gin がログに残す
- Cognito の `/logout` は通さない（[失効とログアウト](../README.md#失効とログアウト)）
- ログアウト前に盗まれたアクセストークンは、有効期限（最大 1 時間）まで使える（[ADR-0002](../../12_ADR/0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)）
- ログアウトは、利用者の状態にかかわらず通す API の 1 つ。退会中でも、規約の再同意待ちでも通す

## DB項目

- なし

## エラー処理

- 204 で返す（返す本文はない）。Cognito での無効化に失敗しても 204 を返す
