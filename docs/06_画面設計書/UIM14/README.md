# [UIM14] ログイン方法の解除の確認

Figma で開く: [`auth_method_remove_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11710)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `auth_method_remove_confirm` | [55:11710](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11710) | [55:11899](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11899) | [55:11741](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11741) | [55:11930](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11930) |

## 概要

機能目的:

- ログイン方法を解除する直前に確かめる

機能概要:

- 解除するログイン方法と、解除した後に残る方法の表示
- ログイン方法の解除

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 解除するログイン方法を表示する |
| 2 | 解除する | ボタン押下 | 全状態 | ログイン方法を解除し、[UIS53](../UIS53/README.md)（`auth_methods`）へ遷移 |
| 3 | キャンセル・閉じる | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| provider | `google` または `email` | 解除するログイン方法 |

画面表示制御:

- 見出しに、解除するログイン方法を示す（例：「Google でのログインを解除しますか？」）
- 解除しても記録・展示・契約はそのまま残ることと、解除した後に使うログイン方法を示す
- Figma は Google の例。メールアドレスとパスワードも同じ形にする

### 2. 解除する

[UIS53 の解除の条件](../UIS53/README.md#3-解除する) に従う。直近 10 分以内にログインしていない場合は、先に [UIS05](../UIS05/README.md)（`login_required`）でログインし直してもらう。
