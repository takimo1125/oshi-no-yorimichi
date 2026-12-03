# トリアージのラベル

Skill は 5 つの決まった役割名でトリアージの状態を呼ぶ。このリポジトリでは、役割名と同じ名前のラベルをそのまま使う（GitHub に作成済み）。

| Skill の役割名 | このリポジトリのラベル | このプロジェクトでの意味 |
| --- | --- | --- |
| `needs-triage` | `needs-triage` | まだ中身を見ていない |
| `needs-info` | `needs-info` | ユーザーの判断待ち。どの文書にも出典がない、画面設計と業務ルールが食い違う、など |
| `ready-for-agent` | `ready-for-agent` | 仕様が決まっていて、エージェントがそのまま作れる |
| `ready-for-human` | `ready-for-human` | 人にしかできない作業が要る。AWS・Stripe・Google の管理画面での設定、Figma の更新など（手順の案内は `wizard`） |
| `wontfix` | `wontfix` | やらない |

Skill が役割名でラベルを指したら（例：「AFK で進められるラベルを付ける」）、この表の「このリポジトリのラベル」を付ける。

種類のラベルは GitHub にもともとある `bug`・`enhancement` を使う。
