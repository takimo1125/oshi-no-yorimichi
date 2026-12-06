# API76 通知の設定の保存

## 処理概要

- `PUT /notification-settings`
- 通知の設定を、送った内容で置き換える
- 参照：データモデル「通知」、UIS33

## 対応画面

- UIS33 通知の設定（「保存する」）
- UIS34 週末便メールの配信停止（「配信を停止する」。[API75](../API75/README.md) で読んだ設定の `is_weekend_digest_email_enabled` だけを false にして送る）

## ビジネスロジック

- 設定の種類は、ソーシャルの動き・週末便・お迎え記念日・展示の公開・書き出しの完了・週刊ギャラリー（`is_weekly_gallery_enabled`）。初期値はオン
- 週末便のメール（`is_weekend_digest_email_enabled`）も、この要求で送る。アプリの中の週末便（`is_weekend_digest_enabled`）とは別に効く。初期値はオフ（[API75](../API75/README.md)）
- 設定でオフにした種類は、通知の行を作らない。ただし月別ページの完成（`notification_type` が `monthly_page`）は、設定の種類に入れないのでオフにできない
- 応答は 200 と、保存した後の通知の設定（[API75](../API75/README.md) と同じ形）

## DB項目

### 更新

- `m_user_notification_setting`（行がない利用者の最初の保存は、行を作る）

## エラー処理

- なし
