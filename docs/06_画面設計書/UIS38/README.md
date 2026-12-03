# [UIS38] 展示プラス

パス：`/plus`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`plus_inactive` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110328)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `plus_inactive` | [19:110328](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110328) | [19:110436](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110436) | [19:110417](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110417) | [19:110535](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110535) |
| `plus_active` | [4:88846](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-88846) | [4:88954](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-88954) | [4:88930](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-88930) | [4:89048](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89048) |
| `plus_cancel_scheduled` | [2177:20648](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20648) | [2177:20704](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20704) | [2177:20680](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20680) | [2177:20731](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2177-20731) |
| `billing_payment_attention` | [4:99506](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99506) | [4:99555](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99555) | [4:99543](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99543) | [4:99583](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99583) |
| `billing_canceled` | [4:99700](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99700) | [4:99750](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99750) | [4:99739](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99739) | [4:99799](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99799) |
| `billing_rejoin` | [4:99810](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99810) | [4:99868](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99868) | [4:99856](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99856) | [4:99924](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99924) |

## 概要

機能目的:

- 展示プラス（月額 300 円）の内容と契約の状態を見てもらい、申し込み・契約の管理へ進んでもらう

機能概要:

- 契約の状態に合わせた表示（未加入・契約中・解約の予約を確認済み・支払い情報の確認が必要・契約終了）
- 申し込み・契約の管理・PDF の書き出しへの導線

関連する機能：G-01、G-02、E-06、E-07

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 契約の状態を取得し、状態に合わせた表示にする |
| 2 | 展示プラスをはじめる | ボタン押下 | `plus_inactive` | [UIS39](../UIS39/README.md)（`billing_checkout_handoff`）へ遷移 |
| 3 | 契約を管理する・お支払い情報を確認する | ボタン押下 | `plus_active`・`plus_cancel_scheduled`・`billing_payment_attention` | [UIS41](../UIS41/README.md)（`billing_portal_handoff`）へ遷移（契約中・解約の予約を確認済み・支払い情報の確認が必要なとき） |
| 4 | PDFを書き出す | ボタン押下 | `plus_active`・`plus_cancel_scheduled` | [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移し、対象の展示を選ぶ |
| 5 | 特定商取引法に基づく表記 | リンク押下 | `plus_inactive` | [UIS47](../UIS47/README.md)（`commerce`）へ遷移 |
| 6 | 設定へ戻る | リンク押下 | `plus_inactive`・`plus_active`・`plus_cancel_scheduled`・`billing_payment_attention` | [UIS31](../UIS31/README.md)（`settings`）へ遷移 |
| 7 | 展示プラスをもう一度はじめる | ボタン押下 | `billing_canceled` | 同じ画面で `billing_rejoin` に切り替え、再申し込みの案内を表示する |
| 8 | お申し込み内容を確認する | ボタン押下 | `billing_rejoin` | [UIS39](../UIS39/README.md)（`billing_checkout_handoff`）へ遷移 |
| 9 | 契約情報へ戻る | ボタン押下 | `billing_rejoin` | 同じ画面で `billing_canceled` に切り替え、終了済みの表示へ戻る |
| 10 | わたしの記録へ・わたしの展示へ | ボタン押下 | `billing_canceled` | [UIS15](../UIS15/README.md)（`diary`）・[UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 11 | 最近のみんなの記録・記録の項目・画像 | 項目押下 | `plus_active`・`plus_cancel_scheduled` | [UIS14](../UIS14/README.md)（`post_detail`）へ遷移 |

## イベント詳細

### 展示プラスの契約条件

| 項目 | 条件 |
| --- | --- |
| 料金 | 月額 300 円（税込の支払総額） |
| 初回の支払い | 申し込み時に初回分を決済し、支払いの確認後に有料機能を開始する |
| 支払方法 | 初版は Stripe Checkout によるカード決済 |
| 契約期間と更新 | 加入日を基準とする 1 か月単位の自動更新（固定の 30 日間ではない）。次回請求日時は Stripe の契約情報を使う |
| 通常の解約 | 次回の自動更新を停止し、支払い済み期間の終了までは有料機能を利用できる |
| 通常解約の返金 | 自己都合の途中解約では日割り返金しない |
| 誤請求などの返金 | 問い合わせを受けて、運営者が一件ずつ判断し、Stripe のダッシュボードから返金する。申し込む画面は作らない |
| 解約予約の取消し | 支払い済み期間の終了前なら、契約管理（カスタマーポータル）から解約の予約を取り消し、自動更新を続けられる。取り消しても支払い済み期間と次回請求日時は変えない。期間の終了後は取り消せず、再申し込み（`billing_rejoin`）で始め直す |
| 退会したとき | 退会の受付時に次回の自動更新を停止する。日割り返金はしない。退会を取り消しても自動更新は再開しない（[UIS35](../UIS35/README.md#退会の期間と公開停止)） |
| 更新の支払い失敗 | 無料の猶予期間は設けず、支払い済み期間の終了後は有料機能を停止する。支払い回復をサーバーで確認してから再開する |
| 支払いの再試行 | 更新の支払いに失敗したら、Stripe の既定（2 週間以内に最大 8 回）で、支払い済みの期間が終わったあとに再試行する。この間、契約情報の画面とサイドバーに「支払い情報の確認が必要」を出し（`billing_payment_attention`）、「契約中」としては扱わず、有料機能は使えない。すべて失敗したら契約を終了する。終了後は再申し込み（`billing_rejoin`）で始め直す |
| 退会を受け付けたあと | 有料機能は使えない。できるのは退会の取り消しだけ（[UIS51](../UIS51/README.md)）。取り消したあと、支払い済みの期間が残っていれば、その終了までは使える |
| 月末の加入 | 更新日は Stripe の決まりに従い、各月の最終日に更新される（例：1 月 31 日に加入→2 月 28 日（うるう年は 29 日）→3 月 31 日→4 月 30 日）。起点は UTC で扱われる。画面の「次回のお支払い日」には、Stripe の次回請求日時を日本時間に直して表示する。加入した時刻によっては、日本時間の加入日と 1 日ずれることがあり、更新日は契約管理の画面に出す請求日時を正とする（理由：起点が UTC で、日本時間の加入日から数えると請求と食い違うため） |
| 展示数と保存容量 | 有料時の展示数に上限を設けない。保存容量の上限は無料・有料とも設けない（[UIS25](../UIS25/README.md#展示数と契約終了後の操作)） |
| 契約終了後のデータ | 閲覧を維持する。展示の保持数と編集・削除は [UIS25](../UIS25/README.md#展示数と契約終了後の操作) に従う |

有料機能の開始・再開は、Stripe からの決済の知らせをサーバーで処理した結果で判定する。ブラウザが戻ったことだけでは開始・再開しない。利用権終了後の PDF の再依頼は [共通仕様](../README.md#書き出しの失敗と再依頼) に従う。

料金は「月額300円（税込）」と表示する。契約中の画面（`plus_active`）には、Stripe の契約情報の次回請求日時を「次回のお支払い日」として表示する。Figma の日付は例で、実際の表示には使わない。契約条件は規約の原稿（[利用規約](../../13_規約原稿/terms.md) 第 8 条・[特定商取引法に基づく表記](../../13_規約原稿/commerce.md)）に反映済み。詳しくは [業務ルール](../../04_ユーザーストーリー/業務ルール.md#有料プラン展示プラス) に書いてある。

### 1. 初期表示

起動パラメータ：なし

画面表示制御：サーバーが持つ契約の状態で表示を変える。Stripe から戻ったことやボタンを押したことだけでは、契約中とみなさない

| 契約の状態 | 表示 | 画面モデル |
| --- | --- | --- |
| 未加入 | できること・料金（無料 0 円・展示プラス月額 300 円）・「展示プラスをはじめる」 | `plus_inactive` |
| 契約中 | 「契約中」・できること・解約後も作成済みの記録と展示は見られること・「契約を管理する」 | `plus_active` |
| 解約の予約を確認済み | `plus_active` と同じ内容。「次回のお支払い日」は出さず、代わりに「解約の予約を受け付けています。○年○月○日まで展示プラスを使えます。予約を取り消すときは「契約を管理する」から手続きできます。」の囲みを出す。日付は Stripe の契約の期間の終わり（`current_period_end_at`） | `plus_cancel_scheduled` |
| 支払い情報の確認が必要 | 支払い情報の確認を求める案内・「お支払い情報を確認する」。有料機能は使えないものとして見せる | `billing_payment_attention` |
| 契約終了 | 作成済みの記録と展示は引き続き見られること・わたしの記録とわたしの展示への導線・「展示プラスをもう一度はじめる」 | `billing_canceled` |
| 申し込みの確認中・確かめられない | この画面は表示せず、[UIS40](../UIS40/README.md) へ遷移する | |
| 解約の反映の確認中 | この画面は表示せず、[UIS42](../UIS42/README.md) へ遷移する | |

- 解約の予約を確認済みの人も、支払い済みの期間は有料機能を使える。この画面に、解約の予約を示す表示を足す。
- 理由：解約の予約は次回の自動更新を止める予約で、次回の支払いがないため「次回のお支払い日」は出せない。[UIS42](../UIS42/README.md) へ移すと、ポータルを開いていないのに戻った時刻が記録されてしまう
- 再申し込みの案内（`billing_rejoin`）では、以前のカードや契約が自動で戻るとは表示しない
- 「設定へ戻る」は展示プラスのどの状態でも出す（[置き場所](../README.md#戻るリンクの置き場所)）

### 3. 契約を管理する・お支払い情報を確認する

支払い情報の確認が必要な場合も、新しい申し込み（Stripe Checkout）へは進ませない。

### 4. PDFを書き出す

まず [UIS25](../UIS25/README.md) で対象の展示を選んでもらい、その展示の [UIS29](../UIS29/README.md)（`exhibition_detail_self`）から [UIM07](../UIM07/README.md) を開く。展示を選ばずに確認モーダルは開かない。有料権限の確認は [UIM07](../UIM07/README.md) に従う。UIS25 に、展示を選ぶための特別な表示は置かない。
