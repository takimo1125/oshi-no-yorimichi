# ENUM03 記録の状態

## 区分値概要

- 目的：下書きと、下書きでない記録を分ける。記録することは、この値を変えるだけで、ID は変わらない。
- 物理名：`status`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_record.status`、[API19](../../../07_API設計書/API19/README.md)、[API20](../../../07_API設計書/API20/README.md)、[API21](../../../07_API設計書/API21/README.md)、[API22](../../../07_API設計書/API22/README.md)、[API25](../../../07_API設計書/API25/README.md)、[API26](../../../07_API設計書/API26/README.md)、[API28](../../../07_API設計書/API28/README.md)
- 補足：応答に `status` を返すのは API19・API20・API21・API22・API28。API25・API26 は、リクエストにも応答にも `status` を持たず、保存するとき `t_record.status` に値を入れるだけ（API29 の応答に `status` はない）。理由：API25・API26 を「API の項目名」として使う API と読み違えないため。
- 補足：「記録」は 08 の説明（下書きか、下書きでない記録か）から決めた論理名。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 下書き | `draft` |  |
| 記録 | `recorded` | 下書きでない記録。画面では「記録する」を押したあとの状態 |
