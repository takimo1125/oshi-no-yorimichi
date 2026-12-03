# [UIS13] 下書き一覧

パス：`/me/drafts`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`drafts` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83134)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `drafts` | [4:83134](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83134) | [4:83210](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83210) | [4:83186](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83186) | [4:83272](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83272) |
| `drafts_empty` | [4:97055](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97055) | [4:97104](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97104) | [4:97088](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97088) | [4:97147](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97147) |

## 概要

機能目的:

- 途中で保存した記録を見つけ、続きを書いてもらう

機能概要:

- 本人の下書きの一覧（本人だけが見られる）、続きを書く、削除

関連する機能：B-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 本人の下書きを表示する |
| 2 | 下書き（記録の項目） | 項目押下 | `drafts` | [UIS11](../UIS11/README.md)（`post_create_photo`）・[UIS11](../UIS11/README.md)（`post_create_text`）へ遷移し、続きを書く |
| 3 | 新しく記録する | ボタン押下 | 全状態 | [UIS11](../UIS11/README.md)（`post_create_photo`）へ遷移 |
| 4 | わたしの記録に戻る | リンク押下 | 全状態 | [UIS15](../UIS15/README.md)（`diary`）へ遷移 |
| 5 | 削除（ごみ箱のアイコン付き） | ボタン押下 | `drafts` | [UIM10](../UIM10/README.md)（`draft_delete_confirm`）を起動し、確認したうえで下書きを削除する |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 「わたしの記録に戻る」は [「戻る」リンクの置き場所](../README.md#戻るリンクの置き場所) に従う
- 下書きを、最後に保存した時刻（`updated_at`）の新しい順に並べ、最後に保存した日ごとにまとめる。日付の見出しは、最後に保存した日にする
- 各下書きには、記録の日付・本文の書き出し・最終保存の日時を表示する。下書きにタイトルはない。日付が空の下書きは「日付なし」と表示する
- 下までスクロールしたら、20 件ずつ自動で読み込む。理由：API が 20 件ずつ返すので、続きを読み込まないと 21 件目から見られなくなるため
- 下書きが 0 件の場合は、0 件の表示と、記録の作成への導線を表示する（`drafts_empty`）

### 2. 下書き

写真のある下書きは `post_create_photo`、文字だけの下書きは `post_create_text` で開く。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| draft_id | 押した下書きの ID | |

### 5. 削除

「削除」の見た目と置き場所は [削除の操作](../README.md#削除の操作) に従う。削除したら一覧を表示し直し、0 件になったら `drafts_empty` にする。
