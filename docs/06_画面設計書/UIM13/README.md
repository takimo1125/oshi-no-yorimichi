# [UIM13] 展示の削除の確認

Figma で開く: [`exhibition_delete_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11416)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `exhibition_delete_confirm` | [49:11416](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11416) | [49:11553](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11553) | [49:11440](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11440) | [49:11577](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11577) |

## 概要

機能目的:

- 展示を削除する直前に確かめる

機能概要:

- 対象の展示の表示と、元の記録は残ることの案内
- 展示の削除

関連する機能：E-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象の展示を表示する |
| 2 | 削除する | ボタン押下 | 全状態 | 展示を削除し、[UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 3 | キャンセル・閉じる | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 削除する展示の ID | |

画面表示制御:

- 展示の表紙とタイトルを表示する
- 元の記録は残ることを示す

### 2. 削除する

画面表示制御:

- 削除したら [UIS25](../UIS25/README.md) の一覧を表示し直す。0 件になった場合は `exhibitions_empty` にする
- 本人が操作する削除と、契約の終了による扱いを区別する。契約が終わっても、展示を自動で削除しない（[展示数と契約終了後の操作](../UIS25/README.md#展示数と契約終了後の操作)）
