# [UIS21] グッズ情報の編集

パス：`/goods/{goods_id}/edit`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`goods_edit` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17072)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `goods_edit` | [2011:17072](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17072) | [2011:17143](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17143) | [4:84837](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84837) | [4:84917](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84917) |
| `goods_edit_photo_failed` | [2011:17598](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17598) | [2011:17671](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17671) | [2013:32180](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32180) | [2013:32221](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32221) |

## 概要

機能目的:

- 登録済みのグッズの情報を直してもらう

機能概要:

- 写真（10 枚まで）・名前・種類・推し・作品・お迎え日・お迎えした場所・公式ページの URL・メモの変更

関連する機能：B-04

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 保存済みのグッズの情報を表示する |
| 2 | 変更を保存 | ボタン押下 | 全状態 | 変更を保存し、[UIS19](../UIS19/README.md)（`goods_detail`）へ遷移 |
| 3 | 戻る（左上） | リンク押下 | 全状態 | 保存せずに [UIS19](../UIS19/README.md)（`goods_detail`）へ遷移 |
| 4 | 写真を追加・× | ボタン押下 | — | 写真を足す・外す。保存時に反映する。10 枚まで |
| 5 | このグッズを削除する | ボタン押下 | 全状態 | [UIM11](../UIM11/README.md)（`goods_delete_confirm`）を起動し、確認したうえでグッズを削除して [UIS18](../UIS18/README.md) へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| goods_id | 編集するグッズの ID | |

画面表示制御:

- 本人のグッズでない場合は編集させない
- 入力欄の並びと見た目は [UIS20](../UIS20/README.md) と同じにし、保存済みの値を入れた状態で表示する。推し・作品の追加は [UIM16](../UIM16/README.md) を開く
- 「変更を保存」を左、「このグッズを削除する」を右に置く（[削除の操作](../README.md#削除の操作)・[「戻る」リンクの置き場所](../README.md#戻るリンクの置き場所)）。写真の追加と ×（外す）は写真の欄で行う

### 2. 変更を保存

入力チェック：[UIS20](../UIS20/README.md) のイベント 3 と同じ

画面表示制御:

- 更新に成功したら [UIS19](../UIS19/README.md) へ遷移する

### 4. 写真を追加・×

アップロードは [UIS20](../UIS20/README.md) のイベント 2 と同じ。新しい写真は保存時に差し替える。

### 5. このグッズを削除する

画面表示制御:

- グッズを削除しても、記録は残す。記録とグッズの結び付きだけを外す
- 削除に成功したら [UIS18](../UIS18/README.md) へ遷移する
