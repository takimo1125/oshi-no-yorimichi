# [UIM11] グッズの削除の確認

Figma で開く: [`goods_delete_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7050)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `goods_delete_confirm` | [39:7050](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7050) | [39:7093](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7093) | [39:7074](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7074) | [39:7117](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7117) |

## 概要

機能目的:

- グッズを削除する直前に、記録への影響を確かめる

機能概要:

- 対象のグッズの表示と、記録は残ることの案内
- グッズの削除

関連する機能：B-04

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象のグッズを表示する |
| 2 | 削除する | ボタン押下 | 全状態 | グッズを削除し、[UIS18](../UIS18/README.md)（`goods_list`）へ遷移 |
| 3 | キャンセル・閉じる | ボタン押下 | — | 削除せずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| goods_id | 削除するグッズの ID | |

画面表示制御:

- グッズの写真と名前を表示する
- 記録は残り、結び付きだけを外すことを示す

### 2. 削除する

画面表示制御:

- 記録は残し、記録とグッズの結び付きだけを外す

### 3. キャンセル・閉じる

呼び出し元（[UIS19](../UIS19/README.md)・[UIS21](../UIS21/README.md)）へ戻る。UIS21 では、入力中の内容を保つ。

理由：[UIM03](../UIM03/README.md) と同じ動きにそろえ、詳細から開いてキャンセルしただけで編集の画面に移ることをなくすため。
