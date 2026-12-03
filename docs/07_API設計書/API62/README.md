# API62 通報

## 処理概要

- `POST /reports`
- 記録・コメント・展示・利用者を通報する
- 参照：機能一覧 H-01、データモデル「通報」、UIM15

## 対応画面

- UIM15 通報（「通報する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API62)
  participant DB as DB
  participant SQS as SQS
  participant Worker as ワーカー
  participant Slack as Slack
  U->>Next: 操作
  Next->>Gin: POST /reports
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>SQS: 通報の通知の仕事を入れる
  Gin-->>Next: 応答
  Next-->>U: 表示
  SQS->>Worker: 受け取る
  Worker->>Slack: 通報を知らせる（通報の公開 ID・対象の種類・通報の理由だけ。IFS03）
```

## ビジネスロジック

- 対象は `target_type`（`record` 記録・`record_comment` 記録のコメント・`exhibition` 展示・`user` 利用者・`exhibition_comment` 展示のコメント。[ENUM07](../../08_データモデル/区分値/ENUM07/README.md)）と `target_id` で送る
- 理由 `reason_type` は必須で、値を 1 つだけ送る（`inappropriate` 不適切と感じる内容・`nuisance` 迷惑な内容・`privacy` 個人情報が含まれる・`other` その他。[ENUM08](../../08_データモデル/区分値/ENUM08/README.md)）。詳しい内容は任意で 500 文字まで
- 同じ人が同じ対象を通報できるのは 1 回だけ
- 通報された人には知らせない
- 届いたら Slack に知らせる（[IFS03](../../09_IF設計書/IFS03/README.md)。送るのはワーカー）。載せるのは通報の公開 ID・対象の種類・通報の理由だけで、通報した人は載せない
- 応答は 201 で、本文はない

## DB項目

### 取得

- 対象（記録・コメント・展示・利用者）

### 登録

- `t_report`（行を足す。要求の `target_type` の値を、同じ名前の列にそのまま入れる）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す（`code` は `required`・`too_long`・`invalid_format`（対象の種類・通報の理由の定義にない値））
- 404：対象が見つからない。他人の「自分だけ」のものも 404
- 409 `already_reported`：同じ対象を、すでに通報している
