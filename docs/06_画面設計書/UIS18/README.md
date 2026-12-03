# [UIS18] わたしのグッズ

パス：`/me/goods`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`goods_list` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84310)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `goods_list` | [4:84310](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84310) | [4:84368](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84368) | [4:84350](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84350) | [4:84418](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84418) |
| `goods_list_empty` | [4:97163](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97163) | [4:97209](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97209) | [4:97194](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97194) | [4:97250](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97250) |
| `goods_list_photo_pending` | [2011:17460](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17460) | [2011:17482](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17482) | [2013:32020](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32020) | [2013:32054](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32054) |

## 概要

機能目的:

- 自分が登録したグッズを一覧で見てもらう

機能概要:

- 本人の登録済みグッズの一覧と、詳細・登録への導線

関連する機能：B-04

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 本人のグッズを表示する |
| 2 | グッズ・グッズの項目・画像 | 項目押下 | `goods_list` | [UIS19](../UIS19/README.md)（`goods_detail`）へ遷移 |
| 3 | グッズを登録 | ボタン押下 | 全状態 | [UIS20](../UIS20/README.md)（`goods_create`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 下までスクロールしたら、20 件ずつ自動で読み込む。理由：API が 20 件ずつ返すので、続きを読み込まないと 21 件目から見られなくなるため
- グッズが 0 件の場合は、0 件の表示と、グッズの登録への導線を表示する（`goods_list_empty`）
- 価格・数量は表示しない

### 2. グッズ

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| goods_id | 押したグッズの ID | |
