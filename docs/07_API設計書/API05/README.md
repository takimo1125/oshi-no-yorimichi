# API05 Googleの認可URLの作成

## 処理概要

- `GET /auth/google/authorization-url`
- Google ログインの開始のために、Cognito の認可 URL を作って Next.js の Route Handler（`GET /auth/google/start`）へ返す
- 参照：READMEの認証とセッション「Google」、UIS05

## 対応画面

- UIS02 新規登録（「Googleで続ける」）、UIS04（「Googleで登録する」）、UIS05 ログイン（「Googleでログイン」）、UIS53 ログイン方法（「Google を追加する」）

## ビジネスロジック

- Gin は `state` と PKCE の検証用の値を作って返す。Route Handler が、それらと `return_to`・`from`（始めた画面）・やり直しの回数を、まとめて 1 つの値として検証用の Cookie（`__Host-google_oauth`、10 分）に入れる。戻ってきたら消す
- Route Handler は、`from` を API05 の依頼にも入れて Gin に渡す。Gin は、`from=auth_methods`（ログイン方法の追加。UIS53）のときは、直近 10 分以内のログインを求める
- `from` は、失敗したときに戻る画面を表す（`signup`＝UIS02、`signup_email`＝UIS04、`login`＝UIS05、`auth_methods`＝UIS53）。`return_to`（ログイン後に進む先）とは別（[認証とセッション：Google](../README.md#google)）
- Google ログインの開始と戻り先は Next.js の Route Handler が担う。開始は `GET /auth/google/start?from=<signup・signup_email・login・auth_methods のどれか>`（任意で `&return_to=<同じサイト内のパス>`）、戻り先は `GET /auth/google/callback`。Cognito のアプリクライアントのコールバック URL には `https://<ドメイン>/auth/google/callback` を登録する
- Route Handler は、Cognito の認可エンドポイント（`identity_provider=Google`）へリダイレクトする
- Google 側は `openid email` のスコープだけで、`sub`・`email`・`email_verified` を受け取る。Cognito の属性の対応付けは `email` と `email_verified` だけにする。前提：`authorize_scopes` から `profile` を外しても動くこと。外せなければ `profile` を付けたままにし、属性の対応付けでは名前・写真を対応付けない

## DB項目

- なし

## エラー処理

- 403 `reauthentication_required`：ログイン方法の追加で、直近 10 分以内のログインがない
