# API06 Googleの戻り先の処理

## 処理概要

- `POST /auth/google/exchanges`
- Next.js の Route Handler（`GET /auth/google/callback`）から認可コードと PKCE の検証用の値を受け取り、Cognito でトークンに交換する。あわせてログイン方法の結び付けの振り分けを行う
- 参照：READMEの認証とセッション「Google」「ログイン方法の結び付け」、UIS05

## 対応画面

- UIS05 ログイン（Google認証後の共通分岐）、UIS02・UIS04（Googleで登録）、UIS53 ログイン方法（Googleの追加）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API06)
  participant DB as DB
  participant Cognito as Cognito
  participant SQS as SQS
  U->>Next: 操作
  Next->>Gin: POST /auth/google/exchanges
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: 認可コードをトークンに交換
  Gin->>Cognito: ListUsers / AdminDeleteUser / AdminLinkProviderForUser（結び付けのとき）
  Gin->>SQS: 結び付けたことを知らせるメールの依頼（自動の結び付け・UIS53 からの追加）
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- ID トークンはその場で読むだけで、保存しない
- Route Handler は、Cookie の `state` を確かめてから検証用の Cookie を消し、認可コードと PKCE の検証用の値を Gin に渡す。Gin は、クライアントシークレットを使って Cognito で認可コードをトークンに交換する。Cognito のアプリクライアントはクライアントシークレット付きで、持つのは Gin だけ。ブラウザも Next.js も Cognito を直接呼ばない
- 結び付けの探し方：Gin は、トークン交換の応答の ID トークンの `identities` クレームかユーザー名から Google の `sub` を取り、`email` と `email_verified` も見る。Cognito の `ListUsers` で、同じメールアドレスのネイティブユーザー（パスワードの利用者。`UserStatus` が `EXTERNAL_PROVIDER` ではないもの）を探す
- 同じメールアドレスのパスワードの利用者がいて、Google が `email_verified` を true としているときは、フェデレーションの利用者を消して結び付け、Google のログインを自動で 1 回やり直させる。結び付けたことはメールで知らせる（SQS に送る依頼を入れる）
- Google が確認済みとしていないときは結び付けず、UIS05 へ `google_not_linked=1` で戻す
- 同じメールアドレスの利用者がいないときは新規登録として、フェデレーションの利用者のアクセストークンを返す。Next.js が通常のログインの Cookie ではなく `__Host-signup_ticket` に入れて UIS03 へ進める（置き方と検証は API04）
- 確認コード待ちのパスワードの利用者がいるときは、ここでは消さず、新規登録と同じにして UIS03 へ進める。その利用者と `registration_completed_at` が NULL の `m_user` の行（と `m_user_profile` の行）は、UIS03 で「登録を完了する」を押した時点（API04）で消す（[認証とセッション：Google での新規登録](../README.md#google-での新規登録)）
- ログイン方法の追加（UIS53）から来たときは、ログイン中の利用者に Google を結び付ける。他の利用者に結び付き済みの場合は、読み取れないように同じ失敗の表示にする。ほかの人の Google は統合しない。追加の目的は `__Host-google_oauth` に持たせ、Route Handler が戻り先の処理で `from` を API06 の依頼に入れて Gin に渡す
- 結び付けたことを知らせるメールは、自動で結び付けたときと、UIS53 から Google を追加できたときに送る。Cognito はこの種のメールを送れないので Amazon SES で送り、送る依頼は結び付けた Gin が SQS に入れる。通知の機能（F-01〜F-06）とは別物（[認証とセッション：結び付けたことを知らせるメール](../README.md#結び付けたことを知らせるメール)）
- 失敗は、始めた画面（UIS02・UIS04・UIS05・UIS53 など）に戻す。どの画面から始めたかは `__Host-google_oauth` に持たせる（[認証とセッション：Google](../README.md#google)）
- 前提：結び付けを Gin の戻り先の処理で行う方式は、同じメールアドレスのパスワードの利用者とフェデレーションの利用者が共存でき、消して結び付けた直後のやり直しのログインがすぐ通り、やり直しで Google の画面に同意画面やアカウント選択が出ないこと（[ADR-0003](../../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）
- `AdminLinkProviderForUser` では、`ProviderAttributeName` を `Cognito_Subject`、値を Google の `sub` にする。結び付けられる側は外部 ID プロバイダーの利用者でなければならず、サインイン済みの外部 ID プロバイダーの利用者を結び付けるには、先にその利用者を消す必要がある
- 複数の Cognito の API 呼び出しは、ひとまとまり（トランザクション）にならない。途中で失敗しても、もう一度同じ処理を通せば正しい状態に戻る作り（冪等）にする。振り分けの決まりは `application/user/` のユースケースに置き、Cognito の操作は interface 越しに `infrastructure/cognito` を使う。Gin の実行ロール（ECS のタスクロール）には、`ListUsers`・`AdminDeleteUser`・`AdminCreateUser`・`AdminSetUserPassword`・`AdminLinkProviderForUser`・`AdminInitiateAuth` などの権限が要る

## 応答

Next.js に伝える結果は、次のとおり。Next.js は、結果に応じて Cookie を書き、画面を進める。

| 結果（`result` の値） | 返すもの | Next.js の動き |
| --- | --- | --- |
| ログインできた（`logged_in`） | Cognito のトークン | トークンの Cookie を書く |
| 結び付けた（`linked`） | トークンは返さない | Google のログインを自動で 1 回やり直す |
| 新規登録（`signup_required`） | フェデレーションの利用者のアクセストークン | `__Host-signup_ticket` に入れて UIS03 へ進める |
| `google_not_linked` | なし | UIS05 へ `google_not_linked=1` で戻す |
| `suspended` | なし | Cookie を消して UIS05 へ `suspended=1` で戻す |
| Google を追加できた（`google_added`） | なし | UIS53 を表示し直す |
| Google を追加できなかった（`google_add_failed`。ほかの利用者に結び付き済みを含む） | なし | UIS53 へ（`auth_methods_error`） |

- 認証の中断・失敗は、始めた画面に戻す（上の「失敗は、始めた画面に…」）。
- 結果は、応答の項目 `result` に、上の表の英語の名前（snake_case の文字列）で返す。`google_not_linked`・`suspended` は、画面へ戻すときのパラメータの名前と同じ。この値は DB に持たず、Gin と Next.js のあいだでだけ使うので、区分値にしない（[認証とセッション：Google](../README.md#google)）

## DB項目

### 取得

- `m_user`（同じメールアドレスの利用者）

### 登録

- なし（DB には登録しない。結び付けたことを知らせるメールの依頼は、SQS の仕事用のキューに入れる。`payload` には、メールの種類（結び付け）と、宛先の利用者の ID と、結び付けた日時（日本時間）を入れる。メールの送信は JOB09）

### 更新

- なし（確認コード待ちの `m_user` の行（と `m_user_profile` の行）の削除は、API04 で行う）

## エラー処理

- 失敗は、始めた画面に戻す（UIS02・UIS04・UIS05 は `google_error=1`、UIS53 は `auth_methods_error`）。`google_not_linked`（Google が確認済みとしていないメールアドレスでメールで登録済みの利用者がいるとき）と `suspended`（利用停止の利用者のとき）は、どの画面から始めても、UIS05 へ `google_not_linked=1`・`suspended=1` で戻す
- 結び付けた直後のやり直しでも結び付け直後のログインに失敗したら、通常の失敗（`google_error=1`）にする
