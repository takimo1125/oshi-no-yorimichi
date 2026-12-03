# API60 展示へのコメント

## 処理概要

- `POST /exhibitions/{exhibition_id}/comments`
- その展示にコメントを書く
- 参照：機能一覧 D-04、データモデル「コメント」「通知」、UIS29

## 対応画面

- UIS29 展示の詳細（「送る」）

## ビジネスロジック

- コメントは必須で 300 文字まで（空は 422 の `required`、超えたら `too_long`）
- ブロック関係にある相手の展示にはコメントできない（相手が見えないのと同じ扱いで 404）。退会受付中・利用停止・登録が途中の人や、運営者が非表示にしたものも同じ（[一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの)）
- コメントは直せない。消すことだけできる
- 応答は 201 と、作ったコメント（[API59](../API59/README.md) の一覧の 1 件と同じ形）
- コメントしたら、対象の持ち主へ通知を作る（F-02）。自分のものへの自分のコメントは通知しない。同じ人が続けて書いても、1 回ごとに通知する。通知の種類は `exhibition_comment`（展示へのコメント）で、`target_id` に、作ったコメントを入れる
- 通知を受ける人が、通知の設定（`m_user_notification_setting`）で、フォロー・いいね・コメントの通知（`is_social_enabled`）をオフにしているときは、通知の行を作らない（行がない利用者は初期値のオン。[データモデル：通知](../../08_データモデル/README.md#m_user_notification_setting)）

## DB項目

### 取得

- `t_exhibition`（対象）
- `m_user_notification_setting`（通知を受ける人の通知の設定）

### 登録

- `t_exhibition_comment`（行を足す）
- `t_notification`（`notification_type` は `exhibition_comment`（展示へのコメント）、`target_id` に作ったコメント）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す（`code` は `required`・`too_long`）
- 404：対象が見つからない。他人の「自分だけ」のものも 404
