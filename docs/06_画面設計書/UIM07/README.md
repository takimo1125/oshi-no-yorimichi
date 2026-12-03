# [UIM07] PDF 書き出しの確認

Figma で開く: [`export_pdf_request` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89430)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `export_pdf_request` | [4:89430](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89430) | [4:89484](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89484) | [4:89467](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89467) | [4:89521](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89521) |

## 概要

機能目的:

- 展示プラスの契約者に、展示の PDF 作成を依頼してもらう

機能概要:

- 書き出す展示の表示（タイトル・記録の件数・期間）
- PDF の作成の依頼

関連する機能：E-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 有料権限を確かめ、書き出す展示を表示する |
| 2 | PDF を作成する | ボタン押下 | 全状態 | PDF の作成を依頼し、[UIS44](../UIS44/README.md)（`export_pdf_processing`）へ遷移 |
| 3 | キャンセル・閉じる | ボタン押下 | — | 依頼せずに [UIS29](../UIS29/README.md) へ戻る |
| 4 | 展示のプレビュー・写真 | 項目押下 | 全状態 | [UIS29](../UIS29/README.md)（`exhibition_detail_self`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 書き出す展示の ID | |

画面表示制御:

- 新しい PDF の書き出し依頼では、有料権限が有効な場合だけ表示する。有料権限がなければ [UIM08](../UIM08/README.md)、申し込みの確認中なら [UIS40](../UIS40/README.md) を表示する。失敗した依頼の再依頼は [UIS44](../UIS44/README.md#5-もう一度書き出す) から行う
- 「展示プラス」の印を付ける

### 2. PDF を作成する

画面表示制御:

- 受け付けたら、受け取った書き出しの ID を `export_id` として [UIS44](../UIS44/README.md) へ渡す
- 依頼時点の内容の保持は [共通仕様](../README.md#書き出しの失敗と再依頼) に従う。依頼している間は、「PDF を作成する」のボタンを押せない。応答が届かなかったときに頼み直すと、同じ内容の PDF が二重にできることがある（[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）
