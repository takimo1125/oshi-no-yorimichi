# [UIS45] 利用規約

パス：`/terms`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`terms` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90055)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `terms` | [4:90055](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90055) | [4:90167](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90167) | [4:90144](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90144) | [4:90250](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90250) |
| `terms`（次の版。`version=upcoming`） | [2177:20499](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20499) | [2177:20557](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20557) | [2177:20535](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20535) | [2177:20592](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20592) |

## 概要

機能目的:

- 利用規約の全文を、誰でも読めるように公開する

機能概要:

- 利用規約の全文の表示
- 目次から各条への移動（PC）

関連する機能：H-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 現在の版の利用規約を表示する。周知を始めた施行前の次の版があるときは、本文の上に知らせを出す |
| 2 | 目次 | 項目押下 | — | 同じページの該当する条までスクロールする |
| 3 | トップページへ | リンク押下 | 全状態 | [UIS01](../UIS01/README.md)（`lp`）へ遷移 |
| 4 | ログイン | リンク押下 | 全状態 | [UIS05](../UIS05/README.md)（`login`）へ遷移 |
| 5 | 次の版を読む・現在の版に戻る | リンク押下 | — | 起動パラメータ `version=upcoming` で、次の版の全文を表示する（現在の版へ戻るリンクも出す） |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| version | `upcoming` | 周知を始めた施行前の次の版を表示するときだけ渡す。渡さないときは現在の版を表示する。[API79](../../07_API設計書/API79/README.md) の `version=upcoming` に対応する |

画面表示制御:

- 本文は DB の現在の版を表示する（[データモデル](../../08_データモデル/README.md#規約の版と同意の記録)）。現在の版は、施行日時が現在以前の版のうち、版の番号が最大のもの
- 未ログインのヘッダーを使う
- PC では左に目次、右に本文を置く。スマホでは本文を 1 列に置く
- 制定日・施行日は、版の表の `enacted_on`・`effective_at` から出して表示する
- 本文の原稿は、[利用規約の原稿](../../13_規約原稿/terms.md)。管理者用のコマンドが、このファイルを読んで版の表に 1 行足す。運営者の氏名・住所は載せず、問い合わせに答える形にする（[ADR-0021](../../12_ADR/0021-運営者の氏名住所は載せず請求があれば開示する.md)）。公開日は、コマンドが制定日で差し込む
- 有料契約は [UIS38](../UIS38/README.md#展示プラスの契約条件)、退会は [UIS35](../UIS35/README.md#退会の期間と公開停止) と条件をそろえる
- 周知を始めた施行前の次の版があるときは、本文の上に「○月○日から次の版に変わります」の知らせを出し、次の版の全文（`version=upcoming`）へのリンクを置く。切り替えではなく、リンクで開く形にする（[UIS45](../UIS45/README.md)・[UIS46](../UIS46/README.md) で同じ形にそろえる）。理由：軽い修正の改定はメールを送らないので、ログインしない人と訪問者にも効力発生日までに知らせるため
- 次の版を表示しているときは、本文の上に「次の版（施行日 ○年○月○日）」と出し、現在の版へ戻るリンクを置く。次の版がない（周知中の版がない）のに `version=upcoming` で開いたときは、[API79](../../07_API設計書/API79/README.md) が 404 を返す。そのときは `version` を付けずに取り直して、現在の版を表示する
- 再同意（[UIS08](../UIS08/README.md)）で使う「現在の版」と、このページの版は一致させる
