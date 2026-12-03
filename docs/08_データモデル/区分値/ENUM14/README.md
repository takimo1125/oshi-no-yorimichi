# ENUM14 メールを止めた理由

## 区分値概要

- 目的：メールを送らないアドレスが、なぜ止まったかを表す。
- 物理名：（API の項目名なし）／ `reason_type`（DB の列名）
- 型：`varchar(32)`
- 使う所：`t_email_suppression.reason_type`
- 補足：API の応答には出さない（サーバーの内部だけで使う）。SES の `bounceType` が Permanent のバウンスと、苦情だけを入れる。一時的なバウンス（Transient）は入れない。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 永続的なバウンス | `permanent_bounce` | SES の `bounceType` が Permanent |
| 苦情 | `complaint` | 受け取った人が迷惑メールとして報告した |
