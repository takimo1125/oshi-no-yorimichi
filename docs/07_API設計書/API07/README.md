# API07 ログイン

## 処理概要

- `POST /auth/login`
- メールアドレスとパスワードでログインし、Cognito のトークンを Next.js へ返す。Next.js がトークンを Cookie に書く
- 参照：READMEの認証とセッション「ログインの流れ」「ログイン失敗の回数制限」、UIS05

## 対応画面

- UIS05 ログイン（「ログイン」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API07)
  participant DB as DB
  participant Cognito as Cognito
  U->>Next: 操作
  Next->>Gin: POST /auth/login
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: InitiateAuth（USER_PASSWORD_AUTH）
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- Gin が Cognito の `InitiateAuth`（`USER_PASSWORD_AUTH`）を呼ぶ。SRP は使わない（[ADR-0016](../../12_ADR/0016-パスワードはUSER_PASSWORD_AUTHで認証し失敗はGinがIPごとに数える.md)）
- 流れ：ブラウザがログインの Server Action を呼び、Server Action が `lib/api` でこの API を呼ぶ。成功したら Gin が Cognito のトークンを JSON で Next.js に返し、Server Action がトークンを Cookie に書く。ブラウザは Cognito を直接呼ばない
- 成功時に書く Cookie は、アクセストークン `__Host-access_token`（Path=`/`、有効期限はトークンと同じ 1 時間）とリフレッシュトークン `__Host-refresh_token`（Path=`/`、30 日）。全 Cookie に HttpOnly・Secure・SameSite=Lax を付ける（Strict にはしない）。ID トークンは保存しない。ログインを保つ期間はログインから 30 日で、使うたびに延ばさない（[ADR-0002](../../12_ADR/0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)）
- ログインの失敗は、送り元の IP ごとに Redis で数える。15 分に 10 回の失敗までは通し、11 回目から 429 を返す。Redis に届かないときは制限せずに通す（[ADR-0006](../../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)）。画面は `type` が `rate_limited` のときだけ UIS05 の「ログインに続けて失敗したため…」を出す。IP で数えるので、メールアドレスが登録されているかどうかにかかわらず同じように止まる
- Cognito のロック：同じ利用者が 5 回続けて失敗すると、1 秒から倍々で最長およそ 15 分まで、その利用者のログインを止める（設定では変えられない）。エラーメッセージは `Password attempts exceeded`。これは「メールアドレスかパスワードが違う」と同じ `type`（`invalid_credentials`）に読み替える（[認証とセッション：拒否したときの応答](../README.md#拒否したときの応答)）
- 利用者の IP は Next.js がヘッダー `x-client-ip` で Gin に渡し、Gin は Cognito にも `ContextData`（`UserContextData`）で渡す。Gin は `api.` のホストから直接届くので、この値は偽れる。偽られても、ALB の WAF（送り元 IP ごとの粗い制限）と Cognito の利用者ごとのロックで守る
- 利用者の存在を隠す設定：Terraform で利用者プールのアプリクライアントに `prevent_user_existence_errors = ENABLED` を明示する（既定は `LEGACY`）。パスワードの認証は `USER_PASSWORD_AUTH` と `ADMIN_USER_PASSWORD_AUTH` を使う
- `m_user.password_login_disabled_at` が入っている利用者は断る。応答は、登録していないメールアドレスと同じ 401 `invalid_credentials` にする（パスワード再設定の API10・API11 は断らず、断るのはこのログインの API だけ。[ADR-0003](../../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）
- 確認コード待ちの利用者は、認証の失敗にせず UIS04 の確認画面へ案内する。確認前の利用者のログインは Cognito の `UserNotConfirmedException` で返るので、Gin はこれを 403 `email_not_confirmed` に読み替えて返す（認証の失敗の 401 `invalid_credentials` にはしない）。この API では確認コードを送り直さない。送り直しは、UIS04 の `signup_email_confirm` を開いたときの [API03](../API03/README.md) だけが行う
- 利用停止の人のログイン：Cookie を消して UIS05（`suspended=1`）へ戻す。ログインの画面には「利用を停止しています」とだけ出す。停止を解いたら、公開範囲は止める前のまま。パスワードでログインしたときは、Cognito では無効化済みなので Cognito のエラーが先に返る。Gin は、そのエラーを `account_suspended` に読み替える

## DB項目

### 取得

- `m_user`（`password_login_disabled_at`・状態の各時刻）

## エラー処理

- 401 `invalid_credentials`：メールアドレスかパスワードが違う（削除対象の利用者・パスワードを解除した利用者・Cognito のロックも同じ）。画面は、この名前のときだけ、フォームに「メールアドレスまたはパスワードが正しくありません。」を出す。Cookie は消さない。ほかの 401（`unauthenticated`）は、Cookie を消してログインへ戻す（[認証とセッション：拒否したときの応答](../README.md#拒否したときの応答)）
- 403 `email_not_confirmed`：確認コードの確認が済んでいない利用者がログインした（Cognito の `UserNotConfirmedException` の読み替え）。画面は、この名前のとき、UIS04 の `signup_email_confirm` へ案内する
- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返し、どの項目かは `pointer` で区別する。`code` は `required`（メールアドレス・パスワードが空）、`invalid_format`（メールアドレスの形が違う・254 文字を超える）。画面でも、メールアドレスの形式を確かめる

- 401・403・429 は項目に結び付かないので、`errors` には 1 件だけ入れ、`pointer` は省き、`code` は `type` と同じ値にする。422 は、項目に結び付くので、上のとおり `pointer` を付け、`code` は `required`・`invalid_format` のどちらかにする
