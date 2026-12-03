# API78 週末便メールの配信停止

## 処理概要

- `POST /unsubscriptions/{unsubscribe_token}`
- 週末便のメールの受け取りを止める。ログインなしで使える
- 参照：UIS34、機能一覧 A-03

## 対応画面

- UIS34 週末便メールの配信停止（「配信を停止する」）

## ビジネスロジック

- アカウントや、ほかの通知の設定は変えない。止めるのは週末便のメールだけ
- 応答は 204 で、本文はない。もう止めてあるときも 204
- `unsubscribe_token` は、暗号論的な乱数 32 バイトを base64url（パディングなし）にした 43 文字。週末便のメールを初めて送るときに作り、作り直さない。置き場所は `m_user_notification_setting.unsubscribe_token`（`varchar(64)`）

## DB項目

### 取得

- `m_user_notification_setting`

### 更新

- `m_user_notification_setting.is_weekend_digest_email_enabled`（false にする）

## エラー処理

- 404：トークンが使えない（見つからない・書き換えられている）

