# ENUM01 同意の経路

## 区分値概要

- 目的：規約に同意した経路を表す。同意の記録に、どの画面で同意したかを残すために使う。
- 物理名：`consent_source_type`（API の項目名・DB の列名。API の応答には出さない）
- 型：`varchar(32)`
- 使う所：`t_user_legal_consent.consent_source_type`、[API01](../../../07_API設計書/API01/README.md)、[API04](../../../07_API設計書/API04/README.md)、[API80](../../../07_API設計書/API80/README.md)、[API85](../../../07_API設計書/API85/README.md)
- 補足：API の応答には出さない（サーバーが書き込むだけ）。出すときの項目名は `consent_source_type`。

## 区分値定義

| 論理名 | 値 | コメント |
| --- | --- | --- |
| メールでの新規登録 | `signup_email` |  |
| Google での新規登録 | `signup_google` |  |
| 再同意 | `reconsent` |  |
| 展示プラスの申し込み | `plus_checkout` | 申し込みの画面（UIS39）で、プライバシーポリシーの現在の版への同意として残す（ADR-0022） |
