# [UIS15] わたしの記録（日付順）

パス：`/me/records`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`diary` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83580)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `diary` | [4:83580](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83580) | [4:83714](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83714) | [4:83681](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83681) | [4:83825](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83825) |
| `diary_empty` | [4:96535](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96535) | [4:96621](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96621) | [4:96599](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96599) | [4:96695](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96695) |

## 概要

機能目的:

- 自分の記録を、公開・自分だけをまとめて日付順に見返してもらう

機能概要:

- 本人の記録を日付順に表示する（月ごと）
- タブ（一覧・カレンダー・月別）での切り替え
- 記録の詳細・編集・作成への導線

関連する機能：B-01、B-02、B-08

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 今月の本人の記録を表示する |
| 2 | 前の月・次の月 | ボタン押下 | — | 同じ画面で表示する月を切り替える |
| 3 | タブ「カレンダー」 | タブ押下 | `diary`・`diary_empty` | `diary` は [UIS16](../UIS16/README.md)（`calendar`）、`diary_empty` は [UIS16](../UIS16/README.md)（`calendar_day_empty`）へ遷移 |
| 4 | タブ「月別」 | タブ押下 | 全状態 | [UIS17](../UIS17/README.md)（`monthly`）へ遷移 |
| 5 | 記録（記録の写真・ひとこと） | 項目押下 | `diary` | [UIS14](../UIS14/README.md)（`own_post_detail`）へ遷移 |
| 6 | 記録する（上の細いバー・スマホのヘッダー） | ボタン押下 | — | [UIS11](../UIS11/README.md) へ遷移 |
| 7 | 下書き | リンク押下 | 全状態 | [UIS13](../UIS13/README.md)（`drafts`）へ遷移 |
| 8 | わたしのグッズ | リンク押下 | 全状態 | [UIS18](../UIS18/README.md)（`goods_list`）へ遷移 |
| 9 | 最初の記録を残す | ボタン押下 | `diary_empty` | [UIS11](../UIS11/README.md)（`post_create_photo`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| month | 表示する月 | 省略したら今月 |

画面表示制御:

- 見出しの下に、タブ「一覧」「カレンダー」「月別」を置き、開いている画面のタブを選んだ状態にする。一覧の中には、月別ページへの案内を置かない
- 日付の縦線に沿って、日ごとに写真の記録と文字の記録を並べる。順番は記録の日付（`recorded_on`）の新しい順で、同じ日の中は記録した時刻（`posted_at`）の新しい順にする。日付の見出しは、記録の日付にする。理由：わたしの記録は思い出を見返す場所なので、一覧は新しい順にする。月別ページ（[UIS17](../UIS17/README.md)）は月を振り返るページなので、月の頭から順に並べる
- 記録に記録した人のアイコンと名前は出さない（理由：すべて本人の記録なので）
- 「記録する」は本文に置かない。PC は上の細いバーの「＋ 記録する」、スマホはヘッダーの「＋ 記録」から進む
- 記録ごとに「公開」「自分だけ」の印を付ける
- 記録が 0 件の場合は「まだ記録がありません。」と、記録の作成への導線を表示する（`diary_empty`）

### 5. 記録

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 押した記録の ID | |
