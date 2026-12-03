# [UIM03] 記録の削除の確認

Figma で開く: [`post_delete_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91331)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `post_delete_confirm` | [4:91331](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91331) | [4:91365](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91365) | [4:91354](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91354) | [4:91388](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91388) |

## 概要

機能目的:

- 自分の記録を削除する直前に確かめる

機能概要:

- 削除する記録の表示と削除の実行

関連する機能：B-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 削除する記録を表示する |
| 2 | 削除する | ボタン押下 | 全状態 | 記録を削除し、[UIS15](../UIS15/README.md)（`diary`）へ遷移 |
| 3 | キャンセル | ボタン押下 | — | 削除せずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 削除する記録の ID | |

画面表示制御:

- 削除する記録と、削除した記録は元に戻せないことを表示する

### 2. 削除する

画面表示制御:

- 削除した記録は、その記録を入れていた展示から外す。展示そのものは残す。その展示の記録が 0 件になっても、展示は消さない（[UIS29](../UIS29/README.md)・[UIS28](../UIS28/README.md)）
- その記録を含む展示から書き出した画像と PDF は、その時点で取り出せなくする。作り直しはしない。記録を自分だけに変えただけでは消さない（[UIS43](../UIS43/README.md)・[UIS44](../UIS44/README.md)）

### 3. キャンセル

呼び出し元（[UIS12](../UIS12/README.md)・[UIS14](../UIS14/README.md)）へ戻る。編集中の内容は保つ。
