# [UIM08] 展示プラスの案内

Figma で開く: [`plus_gate_pdf` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99936)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `plus_gate_pdf` | [4:99936](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99936) | [4:99985](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99985) | [4:99969](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99969) | [4:100018](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100018) |
| `plus_gate_multiple` | [4:100034](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100034) | [4:100083](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100083) | [4:100067](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100067) | [4:100116](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100116) |
| `plus_gate_multiple_from_edit` | [2193:26344](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26344) | [2193:26368](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26368) | [2193:26353](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26353) | [2193:26377](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26377) |

## 概要

機能目的:

- 有料権限のない人に、使おうとした機能が展示プラスのものだと案内する

機能概要:

- 使おうとした機能（PDF の書き出し・複数の展示）の表示と、展示プラスの案内への導線

関連する機能：E-06、E-07、G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 使おうとした機能に合わせた案内を表示する |
| 2 | 展示プラスの内容を見る | ボタン押下 | 全状態 | [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 3 | 展示に戻る・わたしの展示へ戻る・閉じる | ボタン押下 | `plus_gate_pdf`・`plus_gate_multiple`・`plus_gate_multiple_from_edit` | `plus_gate_pdf` は「展示に戻る」で [UIS29](../UIS29/README.md)（`exhibition_detail_self`）。`plus_gate_multiple` は、[UIS25](../UIS25/README.md) から開いたときは「わたしの展示へ戻る」で [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移し、[UIS28](../UIS28/README.md) の保存から開いたとき（`plus_gate_multiple_from_edit`）は「閉じる」で [UIS28](../UIS28/README.md) へ戻る（入力は残す） |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| feature | `pdf_export` または `multiple_exhibitions` | 使おうとした機能 |
| return_to | [UIS28](../UIS28/README.md) のパス（[戻り先](../README.md#戻り先return_to)） | `multiple_exhibitions` で、[UIS28](../UIS28/README.md) の保存（409 `exhibition_limit_reached`）から開いたときだけ渡す。渡さないときは、[UIS25](../UIS25/README.md) の「展示をつくる」から開いたものとして扱う |

画面表示制御:

| feature | 表示 | 画面モデル |
| --- | --- | --- |
| `pdf_export` | 「展示の PDF 書き出しは、展示プラスでご利用いただけます。」と料金 | `plus_gate_pdf` |
| `multiple_exhibitions` | 「複数の展示づくりは、展示プラスでご利用いただけます。」、その下に補足の文「無料では、展示を 1 つまで持てます。」と料金 | `plus_gate_multiple`（UIS28 の保存から開いたときは `plus_gate_multiple_from_edit`） |

- 無料で保持できる展示数は [UIS25](../UIS25/README.md#展示数と契約終了後の操作)、料金と利用権は [契約条件](../UIS38/README.md#展示プラスの契約条件) に従う

### 3. 戻る

`pdf_export` は [UIS29](../UIS29/README.md) へ戻る。`multiple_exhibitions` は、`return_to` がなければ「わたしの展示へ戻る」で [UIS25](../UIS25/README.md) へ戻り、`return_to` が UIS28 のパスのときは「閉じる」にして（`plus_gate_multiple_from_edit`）[UIS28](../UIS28/README.md) へ戻る。戻ったときは、UIS28 の入力が残っている。理由：入力を残すと決めた UIS28 の動きと合い、案内を読んだあとに作業を続けられるため。
