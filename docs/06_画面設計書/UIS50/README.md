# [UIS50] みんなの展示

パス：`/exhibitions`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`public_exhibitions` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82158)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `public_exhibitions` | [4:82158](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82158) | [4:82239](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82239) | [4:82224](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82224) | [4:82315](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82315) |
| `public_exhibitions_following` | [49:8252](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8252) | [49:8420](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8420) | [49:8321](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8321) | [49:8499](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8499) |
| `public_exhibitions_following_empty` | [49:8342](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8342) | [49:8520](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8520) | [49:8398](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8398) | [49:8586](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8586) |
| `public_exhibitions_empty` | [49:10476](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10476) | [49:10566](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10566) | [49:10543](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10543) | [49:10643](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10643) |
| `public_exhibitions_loading` | [2011:18593](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18593) | [2011:18663](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18663) | [2013:31854](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31854) | [2013:31887](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31887) |

## 概要

機能目的:

- ほかの利用者が公開したテーマ展示を眺めてもらう

機能概要:

- 公開された展示の新着一覧と、フォローしている人の展示の一覧
- 展示の詳細・わたしの展示への導線

関連する機能：E-02

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 公開された展示を新しい順に表示する |
| 2 | 新着・フォロー中・新着を見る | タブ押下 | 全状態 | 同じ画面で、新着の展示と、フォローしている人の展示を切り替える。`public_exhibitions`・`public_exhibitions_empty` の「フォロー中」は `public_exhibitions_following` に、`public_exhibitions_following`・`public_exhibitions_following_empty` の「新着」と `public_exhibitions_following_empty` の「新着を見る」は `public_exhibitions` に切り替える |
| 3 | 展示の表紙・タイトル・展示の項目・画像 | 項目押下 | 全状態 | [UIS29](../UIS29/README.md)（`exhibition_detail`）へ遷移 |
| 4 | わたしの展示を見る | ボタン押下 | 全状態 | [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 5 | みんなの記録に戻る | リンク押下 | 全状態 | [UIS09](../UIS09/README.md)（`home`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| tab | `following` | 「フォロー中」のタブのとき。省略したら「新着」 |

画面表示制御:

- 「記録する」は本文に置かない（PC は上の細いバーの「＋ 記録する」、スマホはヘッダーの「＋ 記録」から進む）
- 「新着」「フォロー中」のタブで一覧を切り替える
- 展示ごとに、表紙・タイトル・作者・記録の件数を表示する
- 自分だけの展示と、ほかの人に見える記録が 0 件の展示（記録の削除で 0 件になった展示、入れた記録がすべて自分だけの展示）は表示しない
- 表紙は、表紙にした写真の記録が自分だけのときは、展示の中でいちばん前にある、写真のある公開の記録の写真にする（[UIS29](../UIS29/README.md)）。記録の件数も、ほかの人に見える記録だけを数える
- ブロック・ミュートした利用者の展示は表示しない
- 公開された展示が 0 件のときは、「まだ公開された展示はありません。」と表示し、「わたしの展示を見る」への導線を出す（`public_exhibitions_empty`）
- 下までスクロールしたら 20 件ずつ続きを読み込む

### 2. 新着・フォロー中

「フォロー中」では、フォローしている人の公開された展示を新しい順に表示する（`public_exhibitions_following`）。0 件のときは「フォローしている人の展示は、まだありません。」と「新着を見る」を表示する（`public_exhibitions_following_empty`）。未ログインではログインへ案内する。

### 3. 展示の表紙・タイトル

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 押した展示の ID | |
