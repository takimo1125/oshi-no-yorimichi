# ENUM02 写真の状態

## 区分値概要

- 目的：写真がいまどの段階にあるかを表す。アップロードの発行から、加工が終わって使えるようになるまでを追う。
- 物理名：`status`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_photo.status`、[API16](../../../07_API設計書/API16/README.md)、[API17](../../../07_API設計書/API17/README.md)、[API18](../../../07_API設計書/API18/README.md)、[API20](../../../07_API設計書/API20/README.md)、[API21](../../../07_API設計書/API21/README.md)、[API22](../../../07_API設計書/API22/README.md)、[API25](../../../07_API設計書/API25/README.md)、[API26](../../../07_API設計書/API26/README.md)、[API28](../../../07_API設計書/API28/README.md)、[API29](../../../07_API設計書/API29/README.md)、[API31](../../../07_API設計書/API31/README.md)、[API32](../../../07_API設計書/API32/README.md)、[API33](../../../07_API設計書/API33/README.md)、[API39](../../../07_API設計書/API39/README.md)、[API65](../../../07_API設計書/API65/README.md)、[API66](../../../07_API設計書/API66/README.md)、[API69](../../../07_API設計書/API69/README.md)
- 補足：写真の形（API16 の「応答に入る写真の形」）を返すすべての API で、`status`・`status_display_name` を返す。
- 補足：API18 は、発行した直後の写真がいつも「アップロード中」なので、応答に `status` を返さず、写真の行を `processing` で作るだけ。API17 は、応答のアイコンを API16 と同じ写真の形で返す。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| アップロード中 | `processing` | アップロードを発行しただけで、まだ使えない |
| 使用可 | `ready` | 加工が終わって使える |
| 失敗 | `failed` | 加工に失敗した |
