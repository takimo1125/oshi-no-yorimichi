# [UIM01] 規約の本文

Figma で開く: [`terms_modal` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90939)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `terms_modal` | [4:90939](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90939) | [4:91046](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91046) | [4:91023](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91023) | [4:91130](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91130) |
| `privacy_modal` | [4:91153](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91153) | [4:91242](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91242) | [4:91222](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91222) | [4:91311](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91311) |
| `reconsent_terms_modal` | [4:92065](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92065) | [4:92172](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92172) | [4:92149](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92149) | [4:92256](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92256) |
| `reconsent_privacy_modal` | [4:92279](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92279) | [4:92368](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92368) | [4:92348](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92348) | [4:92437](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-92437) |

## 概要

機能目的:

- 登録や再同意の画面を離れずに、利用規約・プライバシーポリシーの全文を読んでもらう

機能概要:

- 利用規約またはプライバシーポリシーの全文の表示（スクロールできる）
- 全文のページへの導線

関連する機能：H-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 指定された文書の全文を表示する |
| 2 | 閉じる・× | ボタン押下 | — | モーダルを閉じ、呼び出し元へ戻る |
| 3 | 全文を別ページで読む | リンク押下 | `terms_modal`・`reconsent_terms_modal`・`privacy_modal`・`reconsent_privacy_modal` | `terms_modal`・`reconsent_terms_modal` は [UIS45](../UIS45/README.md)（`terms`）、`privacy_modal`・`reconsent_privacy_modal` は [UIS46](../UIS46/README.md)（`privacy`） を新しいタブで開く |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| document | `terms` または `privacy` | 表示する文書 |
| version | `upcoming` | 周知を始めて施行前の新しい版を表示するときだけ付ける。付けないと現在の版。次の版がないとき [API79](../../07_API設計書/API79/README.md) は 404 を返すので、`version` を付けずに取り直して現在の版を表示する |
| caller | `UIS02`・`UIS03`・`UIS04`・`UIS08`・`UIM19` のどれか | 閉じたときの戻り先 |

画面表示制御:

- 位置は [モーダルの位置](../README.md#モーダルの位置) に従う。背景には呼び出し元の画面をそのまま残す
- 登録の画面から開いたもの（`terms_modal`・`privacy_modal`）と再同意の画面から開いたもの（`reconsent_*_modal`）は、背景が違うだけで中身は同じ
- [UIM19](../UIM19/README.md) から開いたときは、`version=upcoming` で施行前の新しい版を表示し、見出しの近くに施行日を添える。見た目は `terms_modal`・`privacy_modal` と同じ。「全文を別ページで読む」は出さない

### 2. 閉じる・×

呼び出し元へ戻る。呼び出し元の入力の内容と同意欄の状態は変えない。

### 3. 全文を別ページで読む

新しいタブで開くので、元の画面の入力内容と同意欄の状態は変わらない。

文書を開いただけ・閉じただけでは同意済みにしない。
