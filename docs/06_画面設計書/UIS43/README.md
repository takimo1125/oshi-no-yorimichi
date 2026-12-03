# [UIS43] ストーリーズ用画像の書き出し

パス：`/exhibitions/{exhibition_id}/story-image`（依頼の前）・`/me/exports/{export_id}`（依頼のあと）（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`export_image_request` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89072)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `export_image_request` | [4:89072](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89072) | [4:89130](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89130) | [4:89117](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89117) | [4:89185](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89185) |
| `export_image_processing` | [4:89198](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89198) | [4:89258](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89258) | [4:89244](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89244) | [4:89295](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89295) |
| `export_image_ready` | [4:89309](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89309) | [4:89374](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89374) | [4:89360](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89360) | [4:89416](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89416) |
| `export_image_failed` | [49:10944](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10944) | [49:11093](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11093) | [49:10991](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10991) | [49:11131](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11131) |
| `export_image_unavailable` | [2161:20249](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20249) | [2161:20361](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20361) | [2161:20389](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20389) | [2161:20398](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2161-20398) |

## 概要

機能目的:

- 自分の展示から、Instagram のストーリーズ用の縦長（9:16）の画像を作ってもらう。記録 1 件からは作らない

機能概要:

- 画像を作る前の確認（作成の依頼）
- 作成中の表示
- 完成した画像の端末への保存
- 作成に失敗した状態の表示と再依頼

関連する機能：E-04、F-05

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 書き出しの状態に合わせた表示にする |
| 2 | 画像をつくる | ボタン押下 | `export_image_request` | 同じ画面で `export_image_processing` に切り替える。画像の作成を依頼する |
| 3 | 画像を保存 | ボタン押下 | — | 完成した画像を端末に保存する |
| 4 | 通知を見る | ボタン押下 | `export_image_processing` | [UIS30](../UIS30/README.md)（`notifications`）へ遷移 |
| 5 | キャンセル・展示に戻る | ボタン押下 | 全状態 | [UIS29](../UIS29/README.md)（`exhibition_detail_self`）（本人の展示の詳細）へ遷移。展示が削除済みなら [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 6 | 対象のプレビュー・画像・プロフィール欄・元になった展示 | 項目押下 | `export_image_processing`・`export_image_ready` | [UIS29](../UIS29/README.md)（`exhibition_detail_self`）（本人の展示の詳細）へ遷移 |
| 7 | もう一度書き出す | 操作実行 | `export_image_failed` | 同じ画面で `export_image_processing` に切り替える。失敗した書き出しの再依頼を受け付ける |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| target_type | `exhibition` | 書き出す対象の種類。展示だけ |
| target_id | 展示の ID | |
| export_id | 書き出しの ID | 依頼受付後の状態確認・失敗後の再依頼・完成の通知から開く場合に使用する |

画面表示制御:

| 状態 | 表示 | 画面モデル |
| --- | --- | --- |
| 依頼の前 | 対象の展示と、出力のサイズ（縦長 9:16）・「画像をつくる」 | `export_image_request` |
| 作成中 | 「完成すると通知でお知らせします。この画面を離れても作成は続きます。」・「通知を見る」 | `export_image_processing` |
| 完成 | 完成した画像・「画像を保存」。作ってから一定の日数（[保存期間は業務ルール](../../04_ユーザーストーリー/業務ルール.md)）で消えることを添える | `export_image_ready` |
| 取り出せない | 完成のあとで、保存期間が過ぎたときは「保存期間が過ぎたため、取り出せません」、収録した記録が削除されたとき（`revoked_at` が入っている）は「収録した記録が削除されたため、取り出せません」。「画像を保存」は出さず、元の展示へ戻る導線を置く。展示も削除済みなら、[UIS25](../UIS25/README.md) へ戻る（[共通の失敗表示と再依頼](../README.md#書き出しの失敗と再依頼)） | `export_image_unavailable` |
| 失敗 | 「画像を作成できませんでした」・元の展示は残っていること・「もう一度書き出す」。対象の展示を削除した後は「対象が削除されたため、書き出せません」とし、「もう一度書き出す」を出さない（[共通の失敗表示と再依頼](../README.md#書き出しの失敗と再依頼)） | `export_image_failed` |

- 作成中の表示には、保存のボタンを出さない
- 画像の保存期間・取り出せなくする時点は [書き出しの失敗と再依頼](../README.md#書き出しの失敗と再依頼) に従う。展示を自分だけに変えても、画像は消さない
- 失敗は通知でも知らせる（種類は完了と同じ「書き出しの完了」）。通知を押したら `export_image_failed` を開く
- 書き出せるのは、本人の展示だけ。ほかの利用者の展示からは書き出せない。サーバー側でも本人以外からの依頼を受け付けない

### 2. 画像をつくる

画面表示制御:

- 依頼を受け付けたら、作成中の表示に切り替える
- この画面に、未保存の変更を確かめる案内は置かない。理由：保存済みの展示の詳細（`exhibition_detail_self`）からだけ開けるため
- 画像はサーバー側で作る。完成したら通知が届く（F-05）。失敗したときも届く（写真の加工の失敗は通知にしない）

作る画像の並べ方:

| 位置 | 入れるもの |
| --- | --- |
| 上 | 「テーマ展示」の印、展示のタイトル、コーラルの下線、期間と記録の数（例：「2026.7 〜 2026.9・4 つの記録」） |
| 中央 | 表紙の写真を大きく 1 枚。その下に、展示に並べた記録の写真を小さく 3 枚（並べた順の先頭から。表紙と同じ写真は除く） |
| 下 | 展示の説明のひとこと（1 行に収まる長さまで）、作った人の表示名、「推しのよりみち」のロゴ |

- 大きさは 1080 × 1920 px。色と文字はデザインシステムに合わせる
- Instagram の表示と重ならないように、上下それぞれ約 250 px には文字や写真を置かない
- 展示の解説の文章は入れない
- 自分だけの記録の写真も、本人が書き出す画像には使う。書き出した画像は本人の手元に保存するもので、展示や記録の公開範囲は変えない
- 見本の画像は、`export_image_ready` の完成した画像の枠に置いている

### 3. 画像を保存

完成した画像を端末に保存する。Instagram への投稿は本人が行い、自動では投稿しない。

### 5. キャンセル・展示に戻る

作成中に画面を離れても、作成は続く。

### 7. もう一度書き出す

[共通の再依頼処理](../README.md#書き出しの失敗と再依頼) に従う。
