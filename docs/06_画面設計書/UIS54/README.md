# [UIS54] フォロー中のタグ

パス：`/settings/tag-follows`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`tag_follows` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26431)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `tag_follows` | [2158:26431](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26431) | [2158:26614](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26614) | [2158:26934](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26934) | [2158:26957](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26957) |
| `tag_follows_empty` | [2158:26716](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26716) | [2158:26866](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26866) | [2158:26980](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26980) | [2158:27000](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-27000) |

## 概要

機能目的:

- 本人がフォローしているタグを確かめ、外せるようにする

機能概要:

- フォロー中のタグの一覧
- フォローの解除・フォローし直し
- 0 件のときの空の表示と、検索への導線

関連する機能：C-03

入口は、設定（[UIS31](../UIS31/README.md)）だけにする。次の 2 案は検討して採らなかった（理由の記録なし）：自分のページ（UIS23）から開く、一覧では外せずタグのページへの入口だけにする。

フォローを外す入口は、タグのページと UIS54 の 2 つになる。

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | [API91](../../07_API設計書/API91/README.md) でフォロー中のタグを取得して表示する |
| 2 | 続きを読み込む | 続きの読み込み | — | 20 件ずつ、続きを一覧の下に足す |
| 3 | タグ | 項目押下 | `tag_follows` | [UIS22](../UIS22/README.md)（`tag`）へ遷移 |
| 4 | フォロー中・フォローする | ボタン押下 | — | 同じ画面で、フォローを外す・フォローし直す |
| 5 | タグを探す | ボタン押下 | `tag_follows_empty` | [UIS24](../UIS24/README.md)（`search_tags`）へ遷移 |
| 6 | 設定へ戻る | ボタン押下 | 全状態 | [UIS31](../UIS31/README.md)（`settings`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 並びは [API91](../../07_API設計書/API91/README.md) のとおり（フォローした時刻の新しい順）
- 各行に、タグ名と説明を出す。利用者が作ったタグは説明なし
- 各行に、フォロー中のとき「フォロー中」のボタンを置く
- フォローしているタグがない場合は、空の表示（`tag_follows_empty`）と、検索（[UIS24](../UIS24/README.md)）でタグを探す導線を出す
- 「設定へ戻る」: [置き場所](../README.md#戻るリンクの置き場所)

### 2. 続きを読み込む

画面表示制御:

- 1 回に 20 件ずつ読み込む（[API91](../../07_API設計書/API91/README.md)）

### 3. フォロー中・フォローする

確認を出さずに、同じ画面でフォローを外す。[UIS22](../UIS22/README.md#2-フォローするフォロー中) の「フォロー中」と同じ動き。

画面表示制御:

- 「フォロー中」を押したら、[API45](../../07_API設計書/API45/README.md) でフォローを外し、その行を「フォローする」の表示に変える。行は一覧に残す
- 「フォローする」を押したら、[API44](../../07_API設計書/API44/README.md) でフォローし直し、「フォロー中」に戻す
- 画面を開き直すと、外したタグは一覧から消える
- 解除しても相手に知らせることはない
