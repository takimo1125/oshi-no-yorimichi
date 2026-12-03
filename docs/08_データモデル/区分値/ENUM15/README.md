# ENUM15 写真の付け先の種類

## 区分値概要

- 目的：写真が何に付くかを表す。アップロードの発行のときに決め、あとから変えない。保存のときに、付け先の種類が合う写真だけを付けられるようにする。付け先の ID は `t_photo.target_id` に持つ。
- 物理名：`target_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_photo.target_type`、[API18](../../../07_API設計書/API18/README.md)、[API17](../../../07_API設計書/API17/README.md)、記録・下書き・グッズの保存の API（[API21](../../../07_API設計書/API21/README.md)・[API22](../../../07_API設計書/API22/README.md)・[API25](../../../07_API設計書/API25/README.md)・[API26](../../../07_API設計書/API26/README.md)・[API31](../../../07_API設計書/API31/README.md)・[API33](../../../07_API設計書/API33/README.md)）
- 補足：API18 の要求で受け取るだけで、応答には出さない（`target_type_display_name` も返さない）。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 記録 | `record` | 記録に付ける写真。下書きも含む（下書きは記録しても同じ写真のまま） |
| グッズ | `goods` | グッズに付ける写真 |
| アイコン | `icon` | プロフィールのアイコン |
