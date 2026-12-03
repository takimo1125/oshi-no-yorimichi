# API53 記録へのいいねの取消し

## 処理概要

- `DELETE /records/{record_id}/likes`
- その記録へのいいねを取り消す
- 参照：データモデル「通知」、UIS14

## 対応画面

- UIS14 記録の詳細（「いいね」をもう一度押す）

## ビジネスロジック

- いいねを取り消したら、その通知（`record_like`）も、同じトランザクションで消す（データモデル「通知」）

## DB項目

### 更新

- `t_record_like`（行を消す）
- `t_notification`（このいいねの通知を消す。`notification_type` は `record_like`、`target_id` がこの記録）

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404。いいねしていないものの DELETE も 404
