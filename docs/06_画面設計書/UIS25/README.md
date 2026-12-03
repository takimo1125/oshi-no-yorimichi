# [UIS25] わたしの展示

パス：`/me/exhibitions`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`exhibitions` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16729)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `exhibitions` | [2011:16729](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16729) | [2011:16753](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16753) | [4:86158](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86158) | [4:86236](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86236) |
| `exhibitions_empty` | [4:97631](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97631) | [4:97680](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97680) | [4:97664](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97664) | [4:97723](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97723) |
| `exhibitions_free` | [2011:16776](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16776) | [2011:16798](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16798) | [49:11529](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11529) | [49:11676](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11676) |
| `exhibitions_hidden_or_empty` | [2076:25725](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2076-25725) | [2076:25765](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2076-25765) | [2076:25749](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2076-25749) | [2076:25788](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2076-25788) |

## 概要

機能目的:

- 自分のテーマ展示を一覧で見て、作成・編集してもらう

機能概要:

- 本人の展示の一覧（公開・自分だけの両方）
- 展示の作成・閲覧・展示プラスの案内への導線（編集は展示の詳細の「編集」から）

関連する機能：E-01、E-02、E-07、G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 本人の展示を表示する |
| 2 | 展示をつくる | ボタン押下 | 全状態 | 保持している展示数と有料権限を確かめ、[UIS26](../UIS26/README.md)（`exhibition_create`）へ遷移するか、`exhibitions_free` で 1 件以上のときは [UIM08](../UIM08/README.md)（`plus_gate_multiple`）を起動 |
| 3 | 展示の表紙・タイトル・見る | 項目押下・リンク押下 | `exhibitions` | [UIS29](../UIS29/README.md)（`exhibition_detail_self`）へ遷移 |
| 4 | 展示プラスについて | ボタン・リンク押下 | `exhibitions`・`exhibitions_free` | `exhibitions` は [UIS38](../UIS38/README.md)（`plus_active`）、`exhibitions_free` は [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 5 | みんなの展示を見る | リンク押下 | 全状態 | [UIS50](../UIS50/README.md)（`public_exhibitions`）へ遷移 |
| 6 | 削除 | ボタン押下 | — | [UIM13](../UIM13/README.md) を起動し、確認したうえで展示を削除する |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 展示ごとに、表紙・タイトル・説明・「公開」「自分だけ」の印を表示する。表紙は、本人が [UIS28](../UIS28/README.md) で選んだ写真（選ばなかったときは写真のある最初の記録の写真）をそのまま見せる
- 運営者が非表示にした展示には、「運営が非表示にしました」の印を付け、印の横に問い合わせの窓口（`support@oshi-no-yorimichi.com`）を出して見せる。本人への通知はしない
- 展示の記録が元の記録の削除で 0 件になっても、展示は消さずに並べる。押して開くと、「記録を選び直してください」と表示する（[UIS28](../UIS28/README.md)）
- 展示が 0 件の場合は「まだ展示がありません。」と、展示の作成への導線を表示する（`exhibitions_empty`）
- 展示プラスの契約が終わった後も、作成済みの展示は表示し、閲覧できる

### 展示数と契約終了後の操作

- 無料で保持できる展示は 1 つ。現在保持している公開・自分だけの展示の合計で判定する（[業務ルール](../../04_ユーザーストーリー/業務ルール.md#有料プラン展示プラス)）
- 有料権限が有効なら、複数の展示を作成できる（上限なし）
- 有料権限がなければ、現在 0 件のときだけ 1 つ作成できる。契約終了後も同じ。削除して 0 件になれば 1 つ作成できる
- 契約終了後も既存展示は件数にかかわらず保持し、閲覧・編集・公開範囲の変更・削除ができる
- 有料権限がなく展示を 1 件以上持っているときは、「無料で持てる展示は 1 つまで」と案内する（`exhibitions_free`）。展示プラスなら複数つくれること・削除すると新しく 1 つつくれることの案内と、展示プラスへのボタンも出す（[4. 展示プラスについて](#4-展示プラスについて)）
- 保存容量の上限は、無料・有料とも設けない（写真の上限は [UIS11](../UIS11/README.md)）

### 2. 展示をつくる

画面表示制御:

- 現在保持している展示が 1 件以上の場合
  - 有料権限が有効なら、[UIS26](../UIS26/README.md) へ遷移する
  - 有料権限がなければ、[UIS26](../UIS26/README.md) へは進まず、[UIM08](../UIM08/README.md) を起動する
  - 申し込みの確認中なら、[UIS40](../UIS40/README.md) へ遷移する
- 現在 0 件の場合は、無料でも [UIS26](../UIS26/README.md) へ遷移する。作成開始時は、[API64](../../07_API設計書/API64/README.md)・[API84](../../07_API設計書/API84/README.md) の値で画面が振り分ける（作成開始時に呼ぶ API はない）。確定するのは初回保存（[API65](../../07_API設計書/API65/README.md)）の 409 `exhibition_limit_reached`

起動パラメータ（[UIM08](../UIM08/README.md) へ渡す）:

| Name | Value | Memo |
| --- | --- | --- |
| feature | `multiple_exhibitions` | 複数の展示 |

### 3. 展示の表紙・タイトル・見る

自分の展示の詳細として開く（`exhibition_detail_self`）。一覧に「編集」のボタンは置かない。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 押した展示の ID | |

### 4. 展示プラスについて

画面表示制御:

- 有料権限がない人には、案内の囲み（`color/blush`）の中に、白抜きボタン「展示プラスについて」を置く（`exhibitions_free`）
- 有料権限がある人には、見出しの横に小さく「展示プラス」の印と、文字のリンク「展示プラスについて」を置く（`exhibitions`）

契約中の表示は、サーバーで有料権限を確認した場合に限る。未加入・確認中などの振り分けは [UIS38](../UIS38/README.md) と [UIS40](../UIS40/README.md) に従う。
