# ENUM08 通報の理由

## 区分値概要

- 目的：通報する理由を表す。画面（UIM15）で 1 つだけ選ぶ。
- 物理名：`reason_type`（API の項目名・DB の列名）
- 型：`varchar(32)`
- 使う所：`t_report.reason_type`、[API62](../../../07_API設計書/API62/README.md)、[API63](../../../07_API設計書/API63/README.md)

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| 不適切と感じる内容 | `inappropriate` |  |
| 迷惑な内容 | `nuisance` |  |
| 個人情報が含まれる | `privacy` |  |
| その他 | `other` |  |
