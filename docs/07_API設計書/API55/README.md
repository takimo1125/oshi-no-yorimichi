# API55 展示へのいいねの取消し

## 処理概要

- `DELETE /exhibitions/{exhibition_id}/likes`
- その展示へのいいねを取り消す
- 参照：データモデル「通知」、UIS29

## 対応画面

- UIS29 展示の詳細（「いいね」をもう一度押す）

## ビジネスロジック

- いいねを取り消したら、その通知（`exhibition_like`）も、同じトランザクションで消す

## DB項目

### 更新

- `t_exhibition_like`（行を消す）
- `t_notification`（このいいねの通知を消す。`notification_type` は `exhibition_like`、`target_id` がこの展示）

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404。いいねしていないものの DELETE も 404
