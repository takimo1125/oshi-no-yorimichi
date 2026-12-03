# [UIS19] グッズの詳細

パス：`/goods/{goods_id}`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`goods_detail` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16820)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `goods_detail` | [2011:16820](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16820) | [2011:16884](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16884) | [4:84505](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84505) | [4:84609](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84609) |
| `goods_detail_other` | [2011:17360](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17360) | [2011:17409](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17409) | [49:10313](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10313) | [49:10427](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10427) |

## 概要

機能目的:

- 1 つのグッズの情報と、それを付けた記録を見てもらう

機能概要:

- グッズの写真（複数枚）・名前・種類・推し・作品・お迎え日・お迎えした場所・公式ページの URL・メモの表示
- そのグッズに結び付いた記録の一覧
- 編集と、このグッズをもとにした登録への導線

関連する機能：B-04、B-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | グッズと関連する記録を表示する |
| 2 | 公式ページ | リンク押下 | — | 公式ページを別のタブで開く |
| 3 | 関連する記録・記録の写真・ひとこと | 項目押下 | `goods_detail`・`goods_detail_other` | `goods_detail` は [UIS14](../UIS14/README.md)（`own_post_detail`）、`goods_detail_other` は [UIS14](../UIS14/README.md)（`post_detail`）へ遷移 |
| 4 | 情報を編集 | ボタン押下 | `goods_detail` | [UIS21](../UIS21/README.md)（`goods_edit`）へ遷移 |
| 5 | わたしのグッズへ戻る | リンク押下 | `goods_detail` | [UIS18](../UIS18/README.md)（`goods_list`）へ遷移 |
| 6 | 記録した人の名前・アイコン | 項目押下 | 全状態 | [UIS23](../UIS23/README.md)（`user_posts`）へ遷移 |
| 7 | このグッズをもとに登録 | ボタン押下 | — | [UIS20](../UIS20/README.md) へ `copy_from` を付けて遷移（本人だけ） |
| 8 | 推し・作品 | 項目押下 | — | [UIS22](../UIS22/README.md) へ遷移 |
| 9 | 写真の左右の矢印・ページの点 | ボタン押下 | — | 同じグッズの写真を切り替える |
| 10 | 削除 | ボタン押下 | `goods_detail` | [UIM11](../UIM11/README.md)（`goods_delete_confirm`）を起動し、確認したうえでグッズを削除して [UIS18](../UIS18/README.md) へ遷移（本人だけ） |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| goods_id | 表示するグッズの ID | |

画面表示制御:

- 本人のグッズの場合は、「情報を編集」と「このグッズをもとに登録」を表示する。右上に「編集」と並べて「削除」を置く（[削除の操作](../README.md#削除の操作)）。お迎えした場所とメモも表示する
- 他の利用者のグッズの場合（[UIS14](../UIS14/README.md) のグッズを押した場合）は、名前・写真・グッズの種類・推し・作品・お迎え日・公式ページの URL と、そのグッズに結び付いた公開記録だけを表示する。お迎えした場所とメモは、本人以外には返さない（サーバー側でも返さない）。自分だけの記録は件数も出さない
- そのグッズに結び付いた記録は、記録した時刻（`posted_at`）の新しい順に並べる。日付の見出しを付けるときは、記録した日（`posted_at` の日）にする
- ほかの利用者がこの画面を開けるのは、そのグッズが本人の公開の記録（下書きでなく、公開）に 1 件以上付いているときだけ。どの公開の記録にも付いていないグッズは [UIS48](../UIS48/README.md) を表示する。本人は、記録に付いていないグッズも開ける
- 他の利用者のグッズは、持ち主とのブロック関係（ブロックしている・されている）・持ち主の退会受付中・利用停止中のいずれかのときは、その人のページ（[UIS23](../UIS23/README.md)）と同じく [UIS48](../UIS48/README.md) を表示する。ミュートしているだけなら見られる
- 写真が 2 枚以上あるときは、[UIS14](../UIS14/README.md) と同じく左右の矢印とページの点でめくる
- 他の利用者のグッズでは、「情報を編集」「このグッズをもとに登録」「わたしのグッズへ戻る」を表示しない。サーバー側でも本人以外の更新を受け付けない（`goods_detail_other`）

### 3. 関連する記録

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| record_id | 押した記録の ID | |

### 7. このグッズをもとに登録

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| copy_from | 表示中のグッズの ID | |
