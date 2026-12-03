# API80 規約への同意の記録

## 処理概要

- `POST /legal-consents`
- 表示した版への同意を記録する。文書ごとに、表示した版の `public_id` を送る
- 参照：データモデル「規約の版と同意の記録」「判定」、UIS08

## 対応画面

- UIS08 規約の再同意（「同意して続ける」）

## ビジネスロジック

- 送られた版が現在の版でなければ断る。断られたら、Next.js は最新の内容を表示し直す
- `is_reconsent_required` が false の軽い修正では、再同意を求めない
- 同じ利用者・同じ版・同じ経路（`consent_source_type`）の同意がすでにあるときは、何も変えずに 204 を返す（何度呼んでも同じ結果。[API81](../API81/README.md) と同じ）。理由：一意制約 `uk_t_user_legal_consent` に当たって 500 にしないため。作ったときは 201（本文はない）

## DB項目

### 取得

- `m_legal_document_version`（現在の版）

### 登録

- `t_user_legal_consent`（`consent_source_type` は `reconsent`（再同意）。[ENUM01](../../08_データモデル/区分値/ENUM01/README.md)）

## エラー処理

- 409 `legal_version_outdated`：同意しようとした規約の版が、もう現在の版でない。Next.js は最新の内容を表示し直す
