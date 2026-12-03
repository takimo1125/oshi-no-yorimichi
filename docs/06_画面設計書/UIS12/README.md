# [UIS12] 記録の編集

パス：`/records/{record_id}/edit`（新しい展示の手順の中では `/exhibitions/new/records/{record_id}/edit`）（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`post_edit` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82886)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `post_edit` | [4:82886](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82886) | [4:83005](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83005) | [4:82977](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82977) | [4:83106](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83106) |
| `post_edit_text` | [4:95511](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-95511) | [4:95606](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-95606) | [4:95586](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-95586) | [4:95691](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-95691) |
| `post_edit_photo_failed` | [2011:17504](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17504) | [2011:17553](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17553) | [2013:32088](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32088) | [2013:32134](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-32134) |

## 概要

機能目的:

- 記録した後の自分の記録を直してもらう

機能概要:

- 日付・写真・ひとこと・記録の種類・タグ・いっしょのグッズ・公開範囲の変更
- 記録の削除への導線

関連する機能：B-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 保存済みの記録の内容を表示する |
| 2 | 写真を追加 | ボタン押下 | — | [UIS11](../UIS11/README.md) のイベント 2 と同じ |
| 3 | 写真の削除アイコン | ボタン押下 | — | 選んだ写真を記録から外す |
| 4 | ＋ グッズを選ぶ | ボタン押下 | 全状態 | [UIS11](../UIS11/README.md) のイベント 5 と同じ。[UIM02](../UIM02/README.md)（`goods_picker`）を起動 |
| 5 | 変更を保存 | ボタン押下 | `post_edit`・`post_edit_text` | 変更を保存し、[UIS14](../UIS14/README.md)（`own_post_detail_updated`）へ遷移（`post_edit`）。[UIS28](../UIS28/README.md) から開いたとき（`return_to` が UIS28 のパス）は、[UIS28](../UIS28/README.md) へ戻る。`post_edit_text` は [UIS14](../UIS14/README.md)（`own_post_detail_text_updated`）へ遷移。保存後の表示はこのイベントに従う（Figma の表示例の配線とは別） |
| 6 | 記録に戻る | リンク押下 | `post_edit`・`post_edit_text` | 写真の編集（`post_edit`）・文字の編集（`post_edit_text`）とも、記録の詳細 [UIS14](../UIS14/README.md)（本人の記録の画面モデル）へ遷移。[UIS28](../UIS28/README.md) から開いたとき（`return_to` が UIS28 のパス）は、[UIS28](../UIS28/README.md) へ戻る（こちらを優先） |
| 7 | この記録を削除 | リンク押下 | 全状態 | [UIM03](../UIM03/README.md)（`post_delete_confirm`）を起動 |
| 8 | タグを追加 | ボタン押下 | 全状態 | [UIS11](../UIS11/README.md) のイベント 4 と同じ。[UIM16](../UIM16/README.md)（`tag_picker`）を起動 |
| 9 | プレビューで確認 | ボタン押下 | — | [UIS11](../UIS11/README.md) のイベント 9 と同じ。「編集に戻る」でこの画面に戻る |
| 10 | 記録の種類 | 選択 | — | [UIS11](../UIS11/README.md) のイベント 10 と同じ |
| 11 | タグ・グッズの × | ボタン押下 | — | [UIS11](../UIS11/README.md) のイベント 11 と同じ |
| 12 | 公開 | 選択 | 全状態 | 同じ画面で選択した値を表示する（選択状態の変更） |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 編集する記録の ID | |
| return_to | 保存・「記録に戻る」のあとに戻る画面のパス（[戻り先](../README.md#戻り先return_to)） | [UIS28](../UIS28/README.md) の「記録を編集」から開いたときだけ渡す（値は、その展示を編集する UIS28 のパス。新規作成中の展示には ID がないので、UIS28 の作成中の手順のパス）。渡さないときは、記録の詳細（[UIS14](../UIS14/README.md)）から開いたものとして扱う |

画面表示制御:

- 本人の記録でなければ [UIS48](../UIS48/README.md) を表示する（記録があるかどうかを明かさない）
- 入力欄の並びと見た目は [UIS11](../UIS11/README.md) と同じにする。日付と記録の種類も変更できる
- 下の操作は [入力する画面の下の操作](../README.md#入力する画面の下の操作)（「変更を保存」を左、「この記録を削除」を右）、見出しは [見出しとボタンの並べ方](../README.md#見出しとボタンの並べ方) に従う
- この画面は、記録の詳細（[UIS14](../UIS14/README.md)）の「編集」から開く。一覧から直接は開かない。展示の編集（[UIS28](../UIS28/README.md)）の「記録を編集」からも開く
- 写真がない記録は `post_edit_text` の表示にする。文字だけの記録にも「いっしょのグッズ」と写真の枠（空の置き場と「＋」）を出す
- 日付・記録の種類・タグ・いっしょのグッズ・公開範囲は、保存済みの値を入れた状態で表示する

### 2. 写真を追加

[UIS11](../UIS11/README.md) のイベント 2 と同じ。

### 5. 変更を保存

入力チェック：[UIS11](../UIS11/README.md) のイベント 8 と同じ

| 項目 | チェック |
| --- | --- |
| 日付 | 必須。今日（日本時間）より後の日付は入れられない。いちばん古い日付に制限はない |

画面表示制御:

- 保存した記録の公開範囲と写真の有無に合った [UIS14](../UIS14/README.md) の表示へ遷移し、どの組み合わせでも保存完了を知らせる
- 表示の切り替えと保存完了の文言は [UIS14 の画面表示制御](../UIS14/README.md#1-初期表示) に従う
- 保存結果を確認できない場合は [共通仕様](../README.md#保存の結果を確認できないとき) に従う
- `return_to` が UIS28 のパスのときは、保存に成功したら [UIS14](../UIS14/README.md) ではなく [UIS28](../UIS28/README.md) へ戻り、更新後の記録の内容を表示する。理由：展示を作る途中で迷子にならないようにするため。仕組みを増やさず、既存の `return_to` を使う。新規作成中の展示から開いたときも同じで、戻ったとき、展示の入力は保たれている（[UIS28](../UIS28/README.md#7-記録を編集)）

起動パラメータ（遷移先へ渡す）:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 編集した記録の ID | |
| saved | `true` | 写真・文字、公開・自分だけを問わず、更新に成功した直後に渡す |

### 6. 記録に戻る

本文の左上に置く「戻る」リンク（[「戻る」リンクの置き場所](../README.md#戻るリンクの置き場所)）で、下の操作には「キャンセル」を置かない。文言は、行き先が記録の詳細なので「記録に戻る」にする（「わたしの記録に戻る」にしない）。[共通の離脱確認](../README.md#未保存の入力と離脱) に従う。変更がある場合は確認し、破棄して移動することを選んだら保存せずに戻る。戻り先は、開く前の画面にする。理由：入力をやめたときは、開く前の画面に戻るのが自然なため。通常は、写真の記録も文字の記録も [UIS14](../UIS14/README.md) の本人の記録の画面モデルへ戻す。`return_to` が UIS28 のパスのときは [UIS28](../UIS28/README.md) へ戻る。

### 7. この記録を削除

削除の入口は [削除の操作](../README.md#削除の操作) に従う。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 編集中の記録の ID | |
