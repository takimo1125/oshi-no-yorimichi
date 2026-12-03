# API79 規約の本文の取得

## 処理概要

- `GET /legal-documents/{document_type}`
- 規約の本文を返す。`document_type` は `terms` か `privacy`。版は、現在の版が基本で、`version=upcoming` で周知を始めた施行前の版も取れる（UIM01 の決まり。UIS45・UIS46 の全文ページも、周知を始めた施行前の新しい版（次の版）を取る。未ログインでも取れる。理由：軽い修正の改定はメールを送らないので、ログインしない人と訪問者にも効力発生日までに知らせるため）
- 参照：データモデル「規約の版と同意の記録」「判定」、UIS45・UIS46・UIM01

## 対応画面

- UIS45 利用規約・UIS46 プライバシーポリシー（初期表示）、UIM01 規約の本文、UIS08 規約の再同意

## ビジネスロジック

- 現在の版は、`effective_at` が現在以前の版のうち、`version` が最大のもの
- 本文は DB の版の表（`m_legal_document_version`）から出す。原稿ファイルは投入元
- 応答には、本文に加えて、版の公開 ID（`public_id`。UIS08 が同意のとき、版の ID として [API80](../API80/README.md) に送る）・制定日（`enacted_on`）・施行日（`effective_at`。UIS45・UIS46 が表示する）を入れる。施行日は日本時間（`+09:00`）の文字列で返す
- 未ログインでも見られる。再同意待ちでも通す
- 特商法の表記（UIS47）は、この API の対象にしない（原稿 `docs/13_規約原稿/commerce.md` が正本で、DB の版には入れない）

## DB項目

### 取得

- `m_legal_document_version`

## エラー処理

- 404：その `document_type` の版が見つからない（`version=upcoming` で周知中の版がないときも）
