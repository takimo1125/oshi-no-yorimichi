# API77 週末便メールの配信停止の確認

## 処理概要

- `GET /unsubscriptions/{unsubscribe_token}`
- メールのリンクに含まれる `unsubscribe_token` が使えるかを返す。ログインなしで使える
- 参照：UIS34

## 対応画面

- UIS34 週末便メールの配信停止（初期表示）

## ビジネスロジック

- リンクが使えない場合は「このリンクは使えません」と出す（画面の決まり）
- トークンは、だれの配信を止めるかを特定する値で、書き換えられないようにする
- `unsubscribe_token` は、暗号論的な乱数 32 バイトを base64url（パディングなし）にした 43 文字。週末便のメールを初めて送るときに作り、作り直さない。置き場所は `m_user_notification_setting.unsubscribe_token`（`varchar(64)`）

## DB項目

### 取得

- `m_user_notification_setting`

## エラー処理

- 404：トークンが使えない（見つからない・書き換えられている）

