# 区分値

区分値（決まった選択肢の値）の定義を、1 つずつこのフォルダに置きます。

- DB には、値（意味のある小文字の snake_case の文字列。例：`public`）を `varchar(32)` の列 `{名前}_type` に入れる。状態の列だけは `status` にする。どちらも API の項目名と同じ名前にする。表示順は表の行の順で、「その他」（`other`）は最後の行に置く
- API は、値を受け取り（送るときは値だけ）、応答には項目名に値、`{項目名}_display_name` に論理名（表示名）を返す。API の応答に出さない区分値もある（ENUM01・ENUM09・ENUM14。ENUM15 は要求で受け取るだけで、応答には出さない）。[ADR-0032](../../12_ADR/0032-区分値は意味のある文字列で持ちAPIは値と表示名を返す.md)
- 区分値ごとに ID `ENUMxx` を振り、`ENUMxx/README.md` に値の一覧を書く。「使う所」には、値を持つ DB の列と、値を返す・受け取る・保存する API をすべて挙げる。応答に返さない API があれば、そのことを「補足」に書く（理由：値を変えるときに、直す API を漏らさないため）。DB の列は [データモデル](../README.md) にある
- 同じ値の集合で意味も同じ列は、1 つの区分値を共有する。`t_photo.content_type`・`m_legal_document_version.document_type`・`t_subscription.status` は区分値にしない

| ENUM | 論理名 | DB の列 | API の項目 |
| --- | --- | --- | --- |
| [ENUM01](./ENUM01/README.md) | 同意の経路 | `t_user_legal_consent.consent_source_type` | なし |
| [ENUM02](./ENUM02/README.md) | 写真の状態 | `t_photo.status` | `status` |
| [ENUM03](./ENUM03/README.md) | 記録の状態 | `t_record.status` | `status` |
| [ENUM04](./ENUM04/README.md) | 記録の種類 | `t_record.record_type` | `record_type` |
| [ENUM05](./ENUM05/README.md) | 公開範囲 | `t_record.visibility_type`、`t_exhibition.visibility_type` | `visibility_type` |
| [ENUM06](./ENUM06/README.md) | グッズの種類 | `m_goods.goods_type` | `goods_type` |
| [ENUM07](./ENUM07/README.md) | 通報の対象の種類 | `t_report.target_type` | `target_type` |
| [ENUM08](./ENUM08/README.md) | 通報の理由 | `t_report.reason_type` | `reason_type` |
| [ENUM09](./ENUM09/README.md) | 通報の対応状態 | `t_report.status` | なし |
| [ENUM10](./ENUM10/README.md) | 通知の種類 | `t_notification.notification_type` | `notification_type` |
| [ENUM11](./ENUM11/README.md) | 書き出しの種類 | `t_export.export_type` | `export_type` |
| [ENUM12](./ENUM12/README.md) | 書き出しの状態 | `t_export.status` | `status` |
| ENUM13 | 欠番（二重送信の鍵をやめたため。[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)） | — | — |
| [ENUM14](./ENUM14/README.md) | メールを止めた理由 | `t_email_suppression.reason_type` | なし |
| [ENUM15](./ENUM15/README.md) | 写真の付け先の種類 | `t_photo.target_type` | `target_type`（要求だけ。応答には出さない） |
