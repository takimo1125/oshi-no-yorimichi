# [UIS16] わたしの記録（カレンダー）

パス：`/me/records/calendar`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`calendar` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83858)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `calendar` | [4:83858](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83858) | [4:84079](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84079) | [4:84048](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84048) | [4:84279](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84279) |
| `calendar_day_empty` | [4:96717](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96717) | [4:96881](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96881) | [4:96860](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96860) | [4:97034](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97034) |

## 概要

機能目的:

- 自分の記録を月のカレンダーで見返してもらう

機能概要:

- タブ（一覧・カレンダー・月別）での切り替え
- 記録のある日に印を付けた月のカレンダー
- 選んだ日の記録の表示
- 記録の種類での絞り込み

関連する機能：B-08

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 今月のカレンダーと、今日の記録を表示する |
| 2 | 日付 | 項目押下 | `calendar`・`calendar_day_empty` | 選んだ日の記録を表示する。同じ画面で切り替える（`calendar` の日付（2日）は `calendar_day_empty`、`calendar_day_empty` の日付（1日・3日・4日）は `calendar`） |
| 3 | 前の月（‹）・次の月（›） | ボタン押下 | 全状態 | 同じ画面で月を切り替える（表示する月を切り替える） |
| 4 | 今日 | ボタン押下 | 全状態 | ほかの月を見ているときも、今月に戻り、今日の日付を選ぶ。選んだ日の記録を表示する。同じ画面（今月・今日の日付を選んだ状態）に切り替える |
| 5 | 記録の種類 | タブ押下 | — | 選んだ種類の記録だけを表示する |
| 6 | タブ「一覧」 | タブ押下 | `calendar`・`calendar_day_empty` | [UIS15](../UIS15/README.md)（`diary`）へ遷移 |
| 7 | タブ「月別」 | タブ押下 | 全状態 | [UIS17](../UIS17/README.md)（`monthly`）へ遷移 |
| 8 | 記録（記録の写真・ひとこと） | 項目押下 | `calendar` | [UIS14](../UIS14/README.md)（`own_post_detail`）へ遷移 |
| 9 | 記録する（上の細いバー・スマホのヘッダー） | ボタン押下 | — | [UIS11](../UIS11/README.md) へ遷移 |
| 10 | 下書き | リンク押下 | 全状態 | [UIS13](../UIS13/README.md)（`drafts`）へ遷移 |
| 11 | わたしのグッズ | リンク押下 | 全状態 | [UIS18](../UIS18/README.md)（`goods_list`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| month | 表示する月 | 省略したら今月 |
| date | 選ぶ日 | 省略したら今日 |

画面表示制御:

- 記録のある日に印を付ける
- PC ではカレンダーを左、選んだ日の記録を右に置く。スマホでは選んだ日の記録をカレンダーの下に置く
- 見出しの下に、タブ「一覧」「カレンダー」「月別」を置き、開いている画面のタブを選んだ状態にする
- 月の見出しの左右に、前の月（‹）・次の月（›）の矢印と「今日」ボタンを置く
- 記録に記録した人のアイコンと名前は出さない
- 「記録する」は本文に置かない。PC は上の細いバーの「＋ 記録する」、スマホはヘッダーの「＋ 記録」から進む
- 月の見出しから月別ページへのリンクは置かない
- 予定を管理する機能は加えない

### 2. 日付

画面表示制御:

- 選んだ日の記録を表示する。選んだ日の中の順番は、記録した時刻（`posted_at`）の新しい順にする。日付の基準は記録の日付（`recorded_on`）で、新しい順にする（[UIS15](../UIS15/README.md) と同じ）
- 選んだ日に記録がない場合は、その日だけを 0 件の表示にする（`calendar_day_empty`）。ほかの日の印はそのまま残す

### 5. 記録の種類

「すべて」「飾った」「連れていった」「迎えた」「参戦した」から選ぶ。初期値は「すべて」。

### 8. 記録

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 押した記録の ID | |
