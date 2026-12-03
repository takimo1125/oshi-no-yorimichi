# ENUM10 通知の種類

## 区分値概要

- 目的：通知の中身を種類で分ける。画面の文言と、押したときの行き先が、種類で決まる。
- 物理名：`notification_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_notification.notification_type`、[API42](../../../07_API設計書/API42/README.md)、[API52](../../../07_API設計書/API52/README.md)、[API54](../../../07_API設計書/API54/README.md)、[API57](../../../07_API設計書/API57/README.md)、[API60](../../../07_API設計書/API60/README.md)（通知を作る）、[API27](../../../07_API設計書/API27/README.md)、[API34](../../../07_API設計書/API34/README.md)、[API43](../../../07_API設計書/API43/README.md)、[API47](../../../07_API設計書/API47/README.md)、[API53](../../../07_API設計書/API53/README.md)、[API55](../../../07_API設計書/API55/README.md)、[API58](../../../07_API設計書/API58/README.md)、[API61](../../../07_API設計書/API61/README.md)、[API67](../../../07_API設計書/API67/README.md)（種類を指定して通知を消す）、[API72](../../../07_API設計書/API72/README.md)（通知の一覧に `notification_type` を返す）

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 記録へのいいね | `record_like` | `target_id` は `t_record.id` |
| フォロー | `follow` |  |
| 記録へのコメント | `record_comment` | `target_id` は `t_record_comment.id` |
| 展示の公開 | `exhibition_published` | フォローしている人の展示の公開（E-03）。`target_id` は `t_exhibition.id` |
| 書き出しの完了 | `export_completed` | `target_id` は `t_export.id` |
| 書き出しの失敗 | `export_failed` | `target_id` は `t_export.id` |
| 月別ページの完成 | `monthly_page` |  |
| 週刊ギャラリーに載った | `weekly_gallery` |  |
| 週末便 | `weekend_digest` |  |
| お迎え記念日 | `goods_anniversary` | `target_id` は `m_goods.id` |
| 展示へのいいね | `exhibition_like` | `target_id` は `t_exhibition.id` |
| 展示へのコメント | `exhibition_comment` | `target_id` は `t_exhibition_comment.id` |

補足：種類ごとに対象の表が 1 つに決まるので、対象の種類の列や区分値は持たない。`target_id` が指すものは種類で決まる（[データモデル：通知](../../README.md#t_notification)、[ADR-0028](../../../12_ADR/0028-通知の対象を通知の種類と1つのIDで持つ.md)）。
