# .agents/skills

Matt Pocock さんの Skill 集（[mattpocock/skills](https://github.com/mattpocock/skills)、MIT ライセンス、[LICENSE-mattpocock-skills](LICENSE-mattpocock-skills)）の 38 個を、v1.3.2 のタグからコピーしたものです。このうち 13 個は、このプロジェクトに合わないため、2026-12-01 に消しました（「消したもの」を参照）。元のカテゴリー分け（engineering・productivity・misc・in-progress）は外し、`<名前>/SKILL.md` の 1 階層に並べています。

2026-12-02 に、入れている Skill を main のコミット fe3b143 に合わせて更新しました（v1.3.2 より新しいタグはまだありません）。変わったのは `domain-modeling`（ADR-FORMAT.md・GLOSSARY-FORMAT.md）・`implement`・`implement-spec`・`to-tickets`・`chief-of-staff` です。同じ時期に足された `perfect-docs`・`software-factory`（どちらも上流では試作中の in-progress）も、同じコミットから入れました。

2026-11-25 に、Matt Pocock さんの Skill 集にはない 5 個を足しました：`cognitive-rhythm-writing`・`d-cards`・`html`・`ja-explainer`・`japanese-tech-writing`。

2026-12-02 に、Cursor の pstack（[cursor/plugins の pstack](https://github.com/cursor/plugins/tree/main/pstack)、MIT ライセンス、`no-comments/LICENSE`）から `no-comments` だけを、コミット 43fc4fd のものからコピーしました。pstack のほかの Skill は入れていません。

## このリポジトリで書き換えたところ

更新するときは、元をコピーし直したあとで、次の変更をやり直します。

- `domain-modeling/ADR-FORMAT.md`：ADR の置き場所を `docs/12_ADR/` に、形式を `docs/12_ADR/TEMPLATE.md`（日本語の見出し。状態と経緯の欄はない）に変え、書き方の決まり 1〜7 と、3 つの条件を満たさない決まりは仕様書に書く旨を足した。上流の「When a decision changes」は、`Considered Options` を「採らなかった案」に、索引と参照の直し方と欠番を足して取り込んだ
- `domain-modeling/SKILL.md`・`improve-codebase-architecture/SKILL.md`：`docs/adr/` を `docs/12_ADR/` に変えた
- 用語集の置き場所をリポジトリ直下から `docs/GLOSSARY.md` に変えた：`domain-modeling` の `SKILL.md`（ファイル構成の図も）と `GLOSSARY-FORMAT.md`、`ask-matt`・`diagnosing-bugs`・`improve-codebase-architecture`・`pr`・`tdd`・`triage`・`wait-what` の `SKILL.md`、`perfect-docs/style.md` で、`` `GLOSSARY.md` `` を `` `docs/GLOSSARY.md` `` に書き換えた
- `to-spec`・`to-tickets`・`triage`・`code-review`・`implement-spec`・`wayfinder` の `SKILL.md`：「設定がなければ `/setup-matt-pocock-skills` を走らせるよう伝える」という文を、`docs/agents/issue-tracker.md`・`docs/agents/triage-labels.md` を読む指示に変えた。`wayfinder` の「設定がなければローカルの Markdown を使う」という文は消した
- `ask-matt/SKILL.md`：`/setup-matt-pocock-skills` は実行済みで、`docs/agents/` を直接直す、と書き換えた。消した Skill への言及も削った
- `no-comments`：レビュー用のサブエージェント Comment Sicko（元は `pstack/agents/comment-sicko.md`）を Skill のフォルダに `comment-sicko.md` として同梱し、`subagent_type` で呼ぶ代わりに、その本文を普通のサブエージェントに渡すようにした。入れていない pstack の Skill（`poteto-mode`・`architect`・`why`・`principle-*`）への言及は、`codebase-design` と `git log -L`・`git blame` に置き換えるか消した。Go のディレクティブ（`//go:build` など）を消さない例外に、`//nolint` を抑制コメントに足した

`/setup-matt-pocock-skills` は消したので、走らせ直せません。`docs/agents/` を直すときは、そのファイルを直接直します。

## 消したもの

次の 13 個は、このプロジェクトに合わないため、2026-12-01 に消しました。

- `scaffold-exercises`：講座の教材づくり用
- `migrate-to-shoehorn`：shoehorn を使う決めごとがない
- `git-guardrails-claude-code`：フックは `.agents/hooks/` に設定済みで、役目を終えた
- `setup-matt-pocock-skills`：走らせ直すと `docs/agents/` を上書きする
- `setup-ts-deep-modules`：dependency-cruiser を使う決めごとがない
- `grill-me`：`grilling` を呼ぶだけで、`grill-with-docs` と重なる
- `claude-handoff`：`handoff` と重なる
- `teach`：学習の記録用で、サービスづくりと目的が違う
- `loop-me`：自分用のワークフローづくり用
- `to-questionnaire`：一人開発なので、他人に答えてもらう質問票は使わない
- `writing-beats`・`writing-fragments`・`writing-shape`：英語の記事執筆用。日本語の文章は `japanese-tech-writing`・`cognitive-rhythm-writing` が受け持つ
