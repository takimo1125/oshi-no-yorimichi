# ENUM07 通報の対象の種類

## 区分値概要

- 目的：通報の対象が何かを表す。対象は、この値と `target_id` の組で持つ。
- 物理名：`target_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_report.target_type`、[API62](../../../07_API設計書/API62/README.md)、[API63](../../../07_API設計書/API63/README.md)
- 補足：物理名の `record` は記録を指す。UIM15 の `target_type` と同じ。コメントは記録用と展示用で表が分かれ、内部 ID が表をまたいで重なるため、種類も 2 つに分ける（[ADR-0015](../../../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 記録 | `record` | 対象は記録（`t_record`） |
| 記録のコメント | `record_comment` | 対象は記録のコメント（`t_record_comment`） |
| 展示 | `exhibition` |  |
| 利用者 | `user` |  |
| 展示のコメント | `exhibition_comment` | 対象は展示のコメント（`t_exhibition_comment`） |
