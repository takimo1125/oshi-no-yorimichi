# ENUM06 グッズの種類

## 区分値概要

- 目的：グッズを種類で分ける。画面（UIS20）の選択肢に対応する。選ばないときは列を空にする。
- 物理名：`goods_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`m_goods.goods_type`、[API30](../../../07_API設計書/API30/README.md)、[API31](../../../07_API設計書/API31/README.md)、[API32](../../../07_API設計書/API32/README.md)、[API33](../../../07_API設計書/API33/README.md)

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| アクリルスタンド | `acrylic_stand` |  |
| 缶バッジ | `can_badge` |  |
| ぬいぐるみ | `plush` |  |
| フィギュア | `figure` |  |
| ブロマイド | `bromide` |  |
| キーホルダー | `keychain` |  |
| タオル | `towel` |  |
| ペンライト | `penlight` |  |
| 衣類 | `clothing` |  |
| CD・Blu-ray | `disc` |  |
| 本 | `book` |  |
| その他 | `other` |  |
