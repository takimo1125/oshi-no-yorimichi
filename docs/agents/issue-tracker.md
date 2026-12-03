# 課題管理：GitHub Issues

推しのよりみちの課題・仕様のチケットは、GitHub Issues（`takimo1125/oshi-no-yorimichi`）に置く。操作はすべて `gh` で行う。`gh` はクローンの中で動かせばリポジトリを自動で選ぶ。

## Issue の書き方

- タイトルと本文は日本語で書く。Skill のテンプレートの見出し（Problem Statement など）も日本語にしてよい。
- 用語は `docs/GLOSSARY.md` と `docs/` の言い方に合わせる（[domain.md](domain.md)）。
- 仕様の正本は `docs/`。Issue は正本の文書を指し（例：`docs/04_ユーザーストーリー/業務ルール.md` の該当箇所）、決まっている条件を Issue に書き写さない。Issue を書いていて仕様を変える必要が出たら、先に正本の文書を直す（AGENTS.md の「仕様変更時の判断ルール」）。
- どの文書にも出典がない条件は、Issue に決め打ちで書かず、ユーザーに確認する。決めたら正本の仕様書に書き、理由を 1 行添える（ADR にするのは、後から変えにくく・理由を知らないと驚かれ・本当にほかの案があった判断だけ）。

## 操作

- **作る**：`gh issue create --title "..." --body "..."`。複数行の本文はヒアドキュメントで渡す。
- **読む**：`gh issue view <番号> --json number,title,body,labels,comments`
- **一覧**：`gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` に、必要に応じて `--label`・`--state` を足す。
- **子 Issue にする**：`gh issue create --parent <親> ...`、または作ったあとで `gh issue edit <親> --add-sub-issue <子>`。
- **ブロック関係**：GitHub の Issue の依存関係を使う。`gh issue create --blocked-by <番号>,<番号> ...`、または `gh issue edit <子> --add-blocked-by <ブロックしている Issue>`。ブロックしている Issue がすべて閉じたら着手できる。
- **開いているブロックの数**：`gh api repos/takimo1125/oshi-no-yorimichi/issues/<番号> --jq .issue_dependencies_summary.blocked_by`（0 なら着手できる）。
- **コメント**：`gh issue comment <番号> --body "..."`
- **ラベルを付ける・外す**：`gh issue edit <番号> --add-label "..."` / `--remove-label "..."`
- **閉じる**：先に `gh issue comment <番号> --body "..."` で理由を書き、そのあと `gh issue close <番号>`。

Issue を作るのは `takimo1125/oshi-no-yorimichi` だけ。セッションで最初に `gh issue create` する前に、`gh repo view --json nameWithOwner` でこのリポジトリを向いていることを確かめる。

## PR をトリアージに含めるか

**PRs as a request surface: no.** 一人で作っているので、外から来る PR を要望として受け付けない。`/triage` は Issue だけを扱う。

## Skill が「issue tracker に公開する」と言ったら

GitHub Issue を作る。

## Skill が「チケットを取ってくる」と言ったら

上の **読む** で読む。

## Wayfinder の操作

`/wayfinder` が使う。**地図**は 1 つの Issue で、その**子 Issue** がチケットになる。

- **ラベル**：`wayfinder:map`・`wayfinder:research`・`wayfinder:prototype`・`wayfinder:grilling`・`wayfinder:task` を使う。まだリポジトリにないので、初めて使うときに `gh label create <名前>` で作る。
- **地図**：`wayfinder:map` を付けた Issue 1 つ。本文に Notes / Decisions-so-far / Fog を持つ。
- **子チケット**：地図の子 Issue にする（上の **子 Issue にする**）。ラベルは `wayfinder:<種類>`。着手したらユーザーに割り当てる。
- **ブロック関係**：上の **ブロック関係** と同じ。
- **着手できるチケットを探す**：地図の開いている子 Issue を並べ、開いているブロックがあるもの（上の **開いているブロックの数**）と、割り当て済みのものを外す。残りのうち地図の並びで先頭のものを取る。
- **着手**：`gh issue edit <番号> --add-assignee @me`。セッションで最初に書き込む操作にする。
- **解決**：`gh issue comment <番号> --body "<答え>"`、`gh issue close <番号>` のあと、地図の Decisions-so-far に要点とリンクを足す。
