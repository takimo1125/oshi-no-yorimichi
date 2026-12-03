# [UIM10] 下書きの削除の確認

Figma で開く: [`draft_delete_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6964)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `draft_delete_confirm` | [39:6964](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6964) | [39:7007](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7007) | [39:6988](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6988) | [39:7031](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7031) |

## 概要

機能目的:

- 下書きを削除する直前に確かめる

機能概要:

- 対象の下書きの表示と削除

関連する機能：B-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象の下書きを表示する |
| 2 | 削除する | ボタン押下 | 全状態 | 下書きを削除し、[UIS13](../UIS13/README.md)（`drafts`）へ遷移 |
| 3 | キャンセル・閉じる | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| draft_id | 削除する下書きの ID | |

画面表示制御:

- 下書きの記録の日付と、写真がある場合は最初の写真を表示する。下書きにタイトルはない。日付が空の下書きは「日付なし」と表示する

### 2. 削除する

画面表示制御:

- 削除したら [UIS13](../UIS13/README.md) の一覧を表示し直す。0 件になったら `drafts_empty` にする
