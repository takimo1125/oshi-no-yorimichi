# API01 メールアドレスで新規登録

## 処理概要

- `POST /auth/signups/email`
- メールアドレスで新規登録を始める。Cognito に利用者を作り、確認コードを送る
- この時点で `m_user` と `m_user_profile` の行（`m_user` の `registration_completed_at` が NULL）を作り、ユーザー名を押さえる
- 参照：READMEの認証とセッション「登録の途中」、UIS04

## 対応画面

- UIS04 メールアドレスで新規登録（「登録する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API01)
  participant DB as DB
  participant Cognito as Cognito
  participant SQS as SQS
  U->>Next: 操作
  Next->>Gin: POST /auth/signups/email
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>Cognito: SignUp（確認コードを送る。登録済みのときは呼ばない）
  Gin->>SQS: すでに登録されていることを知らせるメールの依頼（登録済みのとき）
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- メールアドレスが登録済みでも、画面には同じ結果を返す（登録の有無を読み取れないようにする）。登録済みの人には「すでに登録されています」というメールが届く
- 登録済みかどうかは、Gin が `m_user` から、`lower(email)` が同じ（大文字と小文字を区別しない）で `registration_completed_at` が入っている利用者を探して見分ける。登録済みのときは、Cognito の `SignUp` を呼ばず、DB にも登録せず、JOB09 を仕事用のキューに入れる（`payload` には、メールの種類（登録済み）と、宛先の利用者（登録済みの利用者）の ID を入れる）。ユーザー名の重複（`username_taken`）は、メールアドレスを調べる前に確かめる。メールの文面・送る回数の制限（同じ宛先には 24 時間に 1 通まで）は [認証とセッション：登録済みのメールアドレスで登録が始まったとき](../README.md#登録済みのメールアドレスで登録が始まったとき) が正本
- 登録時の同意は、`t_user_legal_consent` に利用規約とプライバシーポリシーの 2 行を入れる
- Cognito の Username は、ランダムな UUID にする。ログインは Cognito のメールアドレスの別名で行う（[インフラ設計：Cognito](../../11_インフラ設計/README.md#cognito)）
- 呼び出し経路は、ブラウザ → Server Action → `lib/api` → Gin → Cognito。ブラウザも Next.js も Cognito を直接呼ばない。Cookie を読み書きするのは Next.js だけで、Gin は Cookie を読まない
- 確認コードの有効時間は Cognito の既定の 24 時間。期限が切れたら送り直してもらう
- 同じメールアドレスで Google 登録の途中（UIS03 を完了していない）の Cognito 利用者がいる状態でメール登録を始めたら、Gin がその Cognito 利用者と、その `sub` に結び付いた `registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）を消してから進める。外部キーが `ON DELETE CASCADE` ではないので、子の `t_user_legal_consent`・`m_user_profile` を先に消し、最後に `m_user` を消す（[BAT07](../../10_バッチ設計書/BAT07/README.md#処理の流れ)と同じ順）

## DB項目

### 取得

- `m_user`（同じメールアドレスで登録が完了した利用者を探す。Google 登録の途中の行を探す）

### 登録

- 登録済みのメールアドレスでは、登録しない
- `m_user`（`registration_completed_at` は NULL）
- `m_user_profile`
- `t_user_legal_consent`（利用規約・プライバシーポリシーの 2 行、`consent_source_type` は `signup_email`（メールでの新規登録）。[ENUM01](../../08_データモデル/区分値/ENUM01/README.md)）

### 削除

- `t_user_legal_consent`・`m_user_profile`・`m_user`（Google 登録の途中の Cognito 利用者に結び付いた、`registration_completed_at` が NULL の行。この順に、1 つのトランザクションで消す）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`（未入力）、`invalid_format`（メールアドレスの形が違う・254 文字を超える。ユーザー名の長さと文字種の違反。[API の約束：文字数などの上限](../README.md#文字数などの上限)）、`username_taken`（ユーザー名がすでに使われている。大文字と小文字を区別せずに比べる）、`password_policy`（パスワードの条件に合わない）
- 429 `rate_limited`：レート制限を超えた。`Retry-After` ヘッダーを付ける
