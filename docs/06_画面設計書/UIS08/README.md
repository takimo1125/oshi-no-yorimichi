# [UIS08] 規約の再同意

パス：`/reconsent`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`legal_reconsent` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91933)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `legal_reconsent` | [4:91933](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91933) | [4:91999](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91999) | [4:91978](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91978) | [4:92044](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92044) |
| `legal_reconsent_ready` | [4:97739](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97739) | [4:97797](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97797) | [4:97782](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97782) | [4:97840](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97840) |
| `legal_reconsent_terms_only` | [4:97855](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97855) | [4:97896](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97896) | [4:97883](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97883) | [4:97924](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97924) |
| `legal_reconsent_privacy_only` | [4:97937](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97937) | [4:97978](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97978) | [4:97965](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97965) | [4:98006](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98006) |
| `legal_reconsent_terms_checked` | [4:98019](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98019) | [4:98081](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98081) | [4:98060](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98060) | [4:98122](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98122) |
| `legal_reconsent_privacy_checked` | [4:98143](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98143) | [4:98205](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98205) | [4:98184](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98184) | [4:98246](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98246) |
| `legal_reconsent_terms_only_ready` | [4:98267](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98267) | [4:98312](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98312) | [4:98297](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98297) | [4:98342](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98342) |
| `legal_reconsent_privacy_only_ready` | [4:98357](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98357) | [4:98402](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98402) | [4:98387](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98387) | [4:98432](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98432) |

## 概要

機能目的:

- 規約が更新された後、ログインした利用者に更新後の版への同意をもらう

機能概要:

- 更新された文書だけを表示し、文書ごとに同意をもらう（本文の表示・同意しない場合のログアウトを含む）

関連する機能：H-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 同意していない版の文書だけを表示する |
| 2 | 同意欄 | チェック | 同意欄を表示する状態 | 対象の文書すべてを選択したら「同意して続ける」を有効にする。同じ画面で状態を切り替える（下の「同意欄の状態の切り替え」） |
| 3 | 全文を読む | リンク押下 | 利用規約の同意欄を表示するすべての状態（`legal_reconsent`・`legal_reconsent_ready`・`legal_reconsent_terms_only`・`legal_reconsent_terms_only_ready`・`legal_reconsent_terms_checked`・`legal_reconsent_privacy_checked`） | 利用規約は [UIM01](../UIM01/README.md)（`reconsent_terms_modal`）を起動 |
| | | | プライバシーポリシーの同意欄を表示するすべての状態（`legal_reconsent`・`legal_reconsent_ready`・`legal_reconsent_privacy_only`・`legal_reconsent_privacy_only_ready`・`legal_reconsent_terms_checked`・`legal_reconsent_privacy_checked`） | プライバシーポリシーは [UIM01](../UIM01/README.md)（`reconsent_privacy_modal`）を起動 |
| 4 | 同意して続ける | ボタン押下 | `legal_reconsent_ready`・`legal_reconsent_terms_only_ready`・`legal_reconsent_privacy_only_ready` | 同意を記録し、もともと開こうとした画面（Figma では [UIS09](../UIS09/README.md)（`home`））へ遷移 |
| 5 | ログアウト | リンク押下 | 全状態 | ログアウトし、[UIS05](../UIS05/README.md)（`login`）へ遷移 |

同意欄の状態の切り替え（同じ画面）:

| 押す同意欄 | 今の画面モデル | 切り替え後 |
| --- | --- | --- |
| 利用規約 | `legal_reconsent` | `legal_reconsent_terms_checked` |
| 利用規約 | `legal_reconsent_ready` | `legal_reconsent_privacy_checked` |
| 利用規約 | `legal_reconsent_terms_only` | `legal_reconsent_terms_only_ready` |
| 利用規約 | `legal_reconsent_terms_checked` | `legal_reconsent` |
| 利用規約 | `legal_reconsent_privacy_checked` | `legal_reconsent_ready` |
| 利用規約 | `legal_reconsent_terms_only_ready` | `legal_reconsent_terms_only` |
| プライバシーポリシー | `legal_reconsent` | `legal_reconsent_privacy_checked` |
| プライバシーポリシー | `legal_reconsent_ready` | `legal_reconsent_terms_checked` |
| プライバシーポリシー | `legal_reconsent_privacy_only` | `legal_reconsent_privacy_only_ready` |
| プライバシーポリシー | `legal_reconsent_privacy_checked` | `legal_reconsent` |
| プライバシーポリシー | `legal_reconsent_terms_checked` | `legal_reconsent_ready` |
| プライバシーポリシー | `legal_reconsent_privacy_only_ready` | `legal_reconsent_privacy_only` |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| return_to | もともと開こうとした画面のパス（[戻り先](../README.md#戻り先return_to)） | |

画面表示制御:

- 両方の文書が更新されている場合は、2 つの同意欄を表示する（`legal_reconsent`）
- 片方の文書だけが更新されている場合は、その文書の同意欄だけを表示する（`legal_reconsent_terms_only`・`legal_reconsent_privacy_only`）
- 両方に同意済みの場合は、この画面を表示せず `return_to` の画面へ遷移する
- 同意欄は未選択で始め、「同意して続ける」は無効にする
- ヘッダーにはロゴだけを置く
- 「全文を読む」は、プレビューでも、それぞれの本文のモーダルへ必ず遷移させる
- 各同意欄の文書名・「全文を読む」・チェックは左寄せでそろえ、チェックボックスは文の最初の行と位置を合わせる

### 2. 同意欄

画面表示制御:

- 表示している同意欄をすべて選択したら、「同意して続ける」を有効にする（`legal_reconsent_ready`・`legal_reconsent_terms_only_ready`・`legal_reconsent_privacy_only_ready`）。1 つでも未選択の間は無効のまま（`legal_reconsent_terms_checked`・`legal_reconsent_privacy_checked`）
- 選択しただけでは同意を記録しない

### 3. 全文を読む

同意欄の状態は保ったまま [UIM01](../UIM01/README.md) を起動する。開閉しただけでは同意しない。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| document | `terms` または `privacy` | 表示する文書 |
| caller | `UIS08` | 閉じたときの戻り先 |

### 4. 同意して続ける

記録する内容は、利用者・同意した版（版の表の `public_id`）・同意した日時とする。表の定義は [データモデル](../../08_データモデル/README.md#規約の版と同意の記録) にある。

「同意して続ける」は、表示した版の `public_id` を送る。サーバーは、それが現在の版でなければ断る。断られたら、最新の内容を表示し直す。

画面表示制御:

- 記録したら `return_to` の画面へ遷移する。ない場合は [UIS09](../UIS09/README.md) へ遷移する
- 画面を表示した後に文書がさらに更新されていた場合は、古い版への同意として扱わず、最新の内容を表示し直す
- 軽い修正の版（版の表の `is_reconsent_required` が false）では、再同意を求めない。この画面に出るのは、再同意を求める版が施行された文書だけ

### 5. ログアウト

同意せずに利用をやめる出口。ログアウトして [UIS05](../UIS05/README.md) へ遷移する。

ログアウトの置き場所:

- 規約の枠の外の下に 1 か所だけ置く。ヘッダーには置かない

### 補足

ほかの画面の URL を直接開いて再同意を飛ばせないよう、画面の遷移とサーバー側の両方で同意の状態を確かめる。

規約の改定は、施行の前から、利用者に知らせる（何日前からかは [業務ルール](../../04_ユーザーストーリー/業務ルール.md) に従う）。知らせ方は、ログインした直後に出すモーダル（[UIM19](../UIM19/README.md)）と、登録しているメールアドレスへのメールの 2 つ。メールは、改めて同意を求める版のときだけ送り、軽い修正の版はモーダルだけで知らせる（理由：業務ルールの「規約の同意・改定」に合わせるため）。この画面は、施行された後に、ログインした利用者に出す。
