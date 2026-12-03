# [UIS24] 検索

パス：`/search`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`search_tags` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103278)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `search_tags` | [10:103278](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103278) | [10:103356](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103356) | [10:103332](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103332) | [10:103420](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103420) |
| `search_users` | [4:85926](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-85926) | [4:86011](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86011) | [4:85986](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-85986) | [4:86081](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86081) |
| `search_tags_empty` | [4:97265](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97265) | [4:97326](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97326) | [4:97305](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97305) | [4:97376](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97376) |
| `search_users_empty` | [4:97397](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97397) | [4:97458](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97458) | [4:97437](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97437) | [4:97508](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97508) |

## 概要

機能目的:

- タグ名やユーザー名から、見たいタグ・利用者を見つけてもらう

機能概要:

- タグ名での検索
- ユーザー名での検索（当てる先は、ユーザー名と表示名。自己紹介には当てない）
- 本文の検索は行わない（[データモデル：共通の決まり](../../08_データモデル/README.md#共通の決まり)）

関連する機能：C-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | タグの検索を表示する |
| 2 | タグ・ユーザー | タブ押下 | `search_tags`・`search_users`・`search_tags_empty`・`search_users_empty` | 同じ画面で検索の対象を切り替える（`search_tags` ⇄ `search_users`、`search_tags_empty` ⇄ `search_users_empty`） |
| 3 | 検索語の入力・さがす | 入力・ボタン押下 | — | タグは入力に合わせて候補を表示する。ユーザーは「さがす」を押したときに検索する |
| 4 | 検索結果のタグ | 項目押下 | `search_tags` | [UIS22](../UIS22/README.md)（`tag`）へ遷移 |
| 5 | 検索結果のユーザー | 項目押下 | `search_users` | [UIS23](../UIS23/README.md)（`user_posts`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| type | `tags` または `users` | 省略したら `tags` |
| q | 検索する語 | 省略したら未入力 |

`q` が渡された場合は、イベント 3 と同じく検索する。タグの選択は [UIM16](../UIM16/README.md) を使う。未ログインでも利用できる（[未ログインの閲覧](../README.md#未ログインの閲覧)）。

### 2. タグ・ユーザー

入力済みの語は保ち、切り替えた対象で検索し直す。

### 3. 検索語の入力・さがす

入力チェック:

| 項目 | チェック |
| --- | --- |
| 検索する語 | 必須 |

画面表示制御:

- タグの検索では、入力に合わせて候補を表示する。1 文字目から、入力が 0.3 秒止まったときに候補を出す。Figma のタグの検索には「さがす」ボタンがない
- タグの検索では、タグ名と説明を表示する
- ユーザーの検索では、アイコン・表示名・自己紹介を表示する。連絡先・自分だけの記録・活動の状況は出さない
- 結果が 0 件の場合は、見出し・検索欄・タブ（タグ・ユーザー）の下に、中央寄せで「一致するタグが見つかりませんでした。」（ユーザーは「一致するユーザーが見つかりませんでした。」）と、短い補足「別のことばで探してみてください。」だけを表示する（`search_tags_empty`・`search_users_empty`）。ボタンなどは出さない。検索語を直せば、そのまま再検索できる
- 検索結果は、下までスクロールしたら 20 件ずつ自動で読み込む。検索語と対象（タグ・ユーザー）は変えずに続きを読む。理由：API が 20 件ずつ返すので、続きを読み込まないと 21 件目から見られなくなるため
- ミュートしている利用者は、検索結果に出す。ブロック関係にある利用者は出さない（[UIM05](../UIM05/README.md#ブロックの効果)）
- タグもユーザー名も、検索語を含むものがすべて当たる部分一致で検索する。英字の大文字と小文字、全角と半角の違いは区別しない
