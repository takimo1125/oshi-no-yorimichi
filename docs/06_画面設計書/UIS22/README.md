# [UIS22] タグ

パス：`/tags/{tag_name}`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`tag` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84938)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `tag` | [4:84938](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84938) | [4:85034](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-85034) | [4:85010](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-85010) | [4:85116](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-85116) |
| `tag_following` | [4:94171](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-94171) | [4:94264](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-94264) | [4:94243](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-94243) | [4:94346](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-94346) |
| `tag_empty` | [4:96125](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96125) | [4:96175](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96175) | [4:96159](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96159) | [4:96219](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-96219) |
| `tag_loading` | [2011:18142](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18142) | [2011:18195](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18195) | [2013:31502](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31502) | [2013:31543](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31543) |

## 概要

機能目的:

- 1 つのタグが付いた公開記録を眺めてもらい、好きなタグをフォローしてもらう

機能概要:

- タグが付いた公開記録を新しい順に表示する
- タグのフォローと解除

関連する機能：C-02、C-03、F-03

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | タグと、タグが付いた公開された記録を表示する |
| 2 | フォローする・フォロー中 | ボタン押下 | `tag` | 同じ画面で `tag_following` に切り替える（タグのフォローの状態を切り替える） |
| 3 | 記録の写真・ひとこと | 項目押下 | `tag`・`tag_following` | [UIS14](../UIS14/README.md)（`post_detail`）へ遷移 |
| 4 | 記録した人のアイコン・名前 | 項目押下 | `tag`・`tag_following` | [UIS23](../UIS23/README.md)（`user_posts`）へ遷移 |
| 5 | みんなの記録を見る | ボタン押下 | `tag_empty` | 0 件の状態から [UIS09](../UIS09/README.md)（`home`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| tag_name | 表示するタグの名前 | |

画面表示制御:

- 「好きなタグの新着は金曜の週末便で。」を表示する
- フォローしている場合は「フォロー中」、していない場合は「フォローする」を、タグの見出しの横に必ず表示する（`tag_following`・`tag`）。記録が 0 件のとき（`tag_empty`）も表示する
- 記録は、記録した時刻（`posted_at`）の新しい順に並べる。日付の見出しを付けるときは、記録した日（`posted_at` の日）にする
- 記録が 0 件の場合は、0 件の表示にする（`tag_empty`）
- ブロック・ミュートした利用者の記録は表示しない（ログイン時）

### 2. フォローする・フォロー中

画面表示制御:

- フォローを外すのは、このタグのページの「フォロー中」か、フォロー中のタグ（[UIS54](../UIS54/README.md)）から
- 未ログインでは、「フォローする」を押したら [UIS05](../UIS05/README.md)（`login_required`）へ案内する
- 「フォロー中」を押したら、確認を出さずにその場でフォローを解除し、「フォローする」の表示（`tag`）に戻す。解除しても相手に知らせることはない（[データモデル：共通の決まり](../../08_データモデル/README.md#共通の決まり)）

### 補足

フォローしたタグの新着は、毎週金曜 19:00（日本時間）にアプリ内の通知でまとめて届ける。メールは、希望した人にだけ送る（F-03。理由：週末便のメールは最初はオフで、本人がオンにしたときだけ送るため）。
