# [UIS44] PDF 書き出しの状況

パス：`/me/exports/{export_id}`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`export_pdf_processing` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89538)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `export_pdf_processing` | [4:89538](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89538) | [4:89609](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89609) | [4:89594](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89594) | [4:89656](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89656) |
| `export_pdf_ready` | [4:89671](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89671) | [4:89732](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89732) | [4:89719](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89719) | [4:89771](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89771) |
| `export_pdf_failed` | [49:11013](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11013) | [49:11153](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11153) | [49:11070](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11070) | [49:11201](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11201) |
| `export_pdf_unavailable` | [2161:20407](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20407) | [2161:20515](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20515) | [2161:20543](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20543) | [2161:20552](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20552) |

## 概要

機能目的:

- 展示プラスの契約者に、展示の PDF の作成の状況を伝え、完成した PDF を保存してもらう

機能概要:

- 作成中の表示
- 完成した PDF の端末への保存
- 作成に失敗した状態の表示と再依頼

関連する機能：E-06、F-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | PDF の作成の状態に合わせた表示にする |
| 2 | PDF を保存 | ボタン押下 | — | 完成した PDF を端末に保存する |
| 3 | 通知を見る | リンク押下 | `export_pdf_processing` | [UIS30](../UIS30/README.md)（`notifications`）へ遷移 |
| 4 | 展示に戻る | ボタン押下 | 全状態 | [UIS29](../UIS29/README.md)（`exhibition_detail_self`）へ遷移。展示が削除済みなら [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 5 | もう一度書き出す | 操作実行 | `export_pdf_failed` | 同じ画面で `export_pdf_processing` に切り替える。失敗した PDF の書き出しを再依頼する |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| export_id | 書き出しの ID | [UIM07](../UIM07/README.md) の依頼受付後、状態確認・失敗後の再依頼・完成の通知から開く場合に使用する |

画面表示制御:

| 状態 | 表示 | 画面モデル |
| --- | --- | --- |
| 作成中 | 「PDF を作成しています」・収録する記録の一覧・「通知を見る」 | `export_pdf_processing` |
| 完成 | PDF のプレビュー・「PDF を保存」 | `export_pdf_ready` |
| 取り出せない | 完成のあとで、保存期間が過ぎたときは「保存期間が過ぎたため、取り出せません」、収録した記録が削除されたとき（`revoked_at` が入っている）は「収録した記録が削除されたため、取り出せません」。「PDFを保存」は出さず、元の展示へ戻る導線を置く。展示も削除済みなら、[UIS25](../UIS25/README.md) へ戻る（[共通の失敗表示と再依頼](../README.md#書き出しの失敗と再依頼)） | `export_pdf_unavailable` |
| 失敗 | 「PDFを作成できませんでした」・元の展示は残っていること・契約が終わった後でも書き出せること・「もう一度書き出す」。対象の展示を削除した後は「対象が削除されたため、書き出せません」とし、「もう一度書き出す」を出さない（[共通の失敗表示と再依頼](../README.md#書き出しの失敗と再依頼)） | `export_pdf_failed` |

- 作成中の表示には、保存のボタン・進み具合の割合・かかる時間を出さない
- 「収録する記録の一覧」は、依頼したときの記録の並び（今の展示ではなく、書き出しに写したもの。[書き出しの失敗と再依頼](../README.md#書き出しの失敗と再依頼)）から出す
- 有料権限を確かめたうえで依頼された書き出しだけを表示する。無料の利用者の表示と混ぜない

### 2. PDF を保存

完成した PDF ファイルを端末に保存する。追加の料金・ファイルの大きさは表示しない。完成の表示には、作ってから一定の日数（[保存期間は業務ルール](../../04_ユーザーストーリー/業務ルール.md)）で消えることを添える。

### 5. もう一度書き出す

契約終了後の扱いを含め、[共通の再依頼処理](../README.md#書き出しの失敗と再依頼) に従う。

### 補足

PDF はサーバー側で作る。完成したら通知が届く（E-06・F-05）。失敗したときも届く。押したら `export_pdf_failed` を開く（[書き出しの失敗と再依頼](../README.md#書き出しの失敗と再依頼)）。ファイルの保存期間と取り出せなくする時点も同じ。
