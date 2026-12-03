# ENUM12 書き出しの状態

## 区分値概要

- 目的：書き出しの依頼がどこまで進んだかを表す。
- 物理名：`status`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_export.status`、[API87](../../../07_API設計書/API87/README.md)、[API88](../../../07_API設計書/API88/README.md)、[API89](../../../07_API設計書/API89/README.md)
- 補足：再試行（API89）は、`failed` の依頼にだけ使える。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 処理中 | `processing` | 依頼を受け付けた直後の値 |
| 完了 | `completed` |  |
| 失敗 | `failed` |  |
