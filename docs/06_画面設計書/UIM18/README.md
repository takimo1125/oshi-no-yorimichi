# [UIM18] コメントの削除の確認

Figma で開く: [`comment_delete_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17741)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `comment_delete_confirm` | [2059:17741](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17741) | [2059:17757](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17757) | [2059:17750](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17750) | [2059:17767](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17767) |

## 概要

機能目的:

- コメントを削除する直前に確かめる

機能概要:

- 対象のコメントの表示と削除

関連する機能：D-04

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象のコメントを表示する |
| 2 | 削除する | ボタン押下 | 全状態 | コメントを削除し、モーダルを閉じて開いた元の画面（[UIS14](../UIS14/README.md) か [UIS29](../UIS29/README.md)）に戻る |
| 3 | キャンセル・閉じる | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| comment_id | 削除するコメントの ID | |

画面表示制御:

- 対象のコメントと、削除すると元に戻せないことを示す

### 2. 削除する

画面表示制御:

- コメントの一覧を取得し直し、コメントの数も減らす。削除の通知は出さない
- 削除できるのは、自分のコメントと、自分の記録・展示に付いたほかの人のコメントだけ（[UIS14](../UIS14/README.md#コメントの削除)）
