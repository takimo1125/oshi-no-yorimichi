# ENUM05 公開範囲

## 区分値概要

- 目的：記録・展示を、ほかの人に見せるかどうかを表す。「自分だけ」は本人以外には返さない。
- 物理名：`visibility_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_record.visibility_type`、`t_exhibition.visibility_type`、[API20](../../../07_API設計書/API20/README.md)、[API21](../../../07_API設計書/API21/README.md)、[API22](../../../07_API設計書/API22/README.md)、[API24](../../../07_API設計書/API24/README.md)、[API25](../../../07_API設計書/API25/README.md)、[API26](../../../07_API設計書/API26/README.md)、[API28](../../../07_API設計書/API28/README.md)、[API29](../../../07_API設計書/API29/README.md)、[API40](../../../07_API設計書/API40/README.md)、[API41](../../../07_API設計書/API41/README.md)、[API64](../../../07_API設計書/API64/README.md)、[API65](../../../07_API設計書/API65/README.md)、[API66](../../../07_API設計書/API66/README.md)、[API68](../../../07_API設計書/API68/README.md)、[API69](../../../07_API設計書/API69/README.md)
- 補足：記録と展示で、値の集合も意味も同じなので 1 つにする。下書きでは空を許す（`t_record` のみ）。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 公開 | `public` |  |
| 自分だけ | `private` |  |
