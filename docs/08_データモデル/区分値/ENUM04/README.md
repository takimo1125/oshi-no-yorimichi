# ENUM04 記録の種類

## 区分値概要

- 目的：記録を、推しとの過ごし方で分ける。任意で、選ばないときは列を空にする。
- 物理名：`record_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_record.record_type`、[API20](../../../07_API設計書/API20/README.md)、[API21](../../../07_API設計書/API21/README.md)、[API22](../../../07_API設計書/API22/README.md)、[API24](../../../07_API設計書/API24/README.md)、[API25](../../../07_API設計書/API25/README.md)、[API26](../../../07_API設計書/API26/README.md)、[API28](../../../07_API設計書/API28/README.md)、[API29](../../../07_API設計書/API29/README.md)
- 補足：ほかの記録の一覧の API（API36・API40 など）が記録を返すときも、同じ項目で返す。UIS16 の絞り込み（「すべて」＋4 つ）は、画面側で扱う（API24 はサーバーで絞り込まない）。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 飾った | `displayed` |  |
| 連れていった | `carried` |  |
| 迎えた | `welcomed` |  |
| 参戦した | `attended` |  |
