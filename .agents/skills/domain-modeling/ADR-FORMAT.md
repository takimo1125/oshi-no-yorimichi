# ADR Format

ADRs live in `docs/12_ADR/` and use sequential numbering: `0001-slug.md`, `0002-slug.md`, etc. Scan `docs/12_ADR/` for the highest existing number and increment by one. The index is `docs/12_ADR/README.md`: add the new ADR there.

## Template

Copy [`docs/12_ADR/TEMPLATE.md`](../../../docs/12_ADR/TEMPLATE.md) and fill every section: 背景・決めたこと・理由・採らなかった案・結果・関連する文書. The heading is `# ADR-NNNN: {title}` with the same number as the file name. Write the body in Japanese, like the rest of `docs/`. There is no status line: an ADR in `docs/12_ADR/` is in force, and one that no longer holds is deleted (see below).

## Writing rules

1. 「決めたこと」には今の形だけを書く。値・手順・API 名・列名などの細部は書かず、仕様書の節へリンクする。
2. 1 本に 1 つの判断だけを書く。別の判断が混ざったら分ける。
3. 「理由」が分からないまま ADR を書かない。「記録なし」と書く代わりに、本人に聞いてから書く。
4. 「結果」に悪い点が 1 つも書けない判断は、ADR にしない。本当の代替案がなかったしるしとみなす。
5. 本文には日付を書かない。公式文書などの出典を確かめた日だけは、出典に添えてよい。
6. 目安の長さは本文 60 行・4,000 字まで。超えたら細部を仕様書へ移す。
7. ファイル名は `NNNN-<タイトルから空白・句読点・記号を除いたもの>.md`。タイトルを変えたらファイル名も合わせ、参照を一緒に直す。

## When a decision changes

The spec in `docs/` (and later the code) says _what_ the app does, and stays the source of truth for it. An ADR adds _why_. When the decision moves on from an ADR, write a new ADR for the new decision, list the old approach in its 採らなかった案 ("こうしていたが、〜のためやめた"), and delete the old ADR. Git keeps it. Remove the old ADR from the index and point its references to the new one. Its number stays unused. Also delete any ADR that fails the bar below, after moving its rule and reason into the spec that owns it.

## When to offer an ADR

All three of these must be true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will look at the code and wonder "why on earth did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If a decision is easy to reverse, skip it: you'll just reverse it. If it's not surprising, nobody will wonder why. If there was no real alternative, there's nothing to record beyond "we did the obvious thing."

A decision that misses a condition goes into the spec that owns it (the document in AGENTS.md's reference table), with the reason as one line (`理由：〜`).

### What qualifies

- **Architectural shape.** "We're using a monorepo." "The write model is event-sourced, the read model is projected into Postgres."
- **Integration patterns between contexts.** "Ordering and Billing communicate via domain events, not synchronous HTTP."
- **Technology choices that carry lock-in.** Database, message bus, auth provider, deployment target. Not every library: just the ones that would take a quarter to swap out.
- **Boundary and scope decisions.** "Customer data is owned by the Customer context; other contexts reference it by ID only." The explicit no-s are as valuable as the yes-s.
- **Deliberate deviations from the obvious path.** "We're using manual SQL instead of an ORM because X." Anything where a reasonable reader would assume the opposite. These stop the next engineer from "fixing" something that was deliberate.
- **Constraints not visible in the code.** "We can't use AWS because of compliance requirements." "Response times must be under 200ms because of the partner API contract."
- **Rejected alternatives when the rejection is non-obvious.** If you considered GraphQL and picked REST for subtle reasons, record it; otherwise someone will suggest GraphQL again in six months.
