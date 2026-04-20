# Examples

Two kinds of artifacts live here.

## (a) Canonical examples (curated by DBA)

Hand-picked, fully filled-in instances of each template. These are the
gold standard the runtime skill pattern-matches against during
classification.

Naming: `<type>__canonical.md` (e.g. `add_column_nullable__canonical.md`).

## (b) Post-merge diffs (captured after reviewer edits)

When a human reviewer edits the generated SQL before merging, the edit
is captured here as a record of what the runtime skill got wrong.

Naming: `<YYYYMMDD>__<JIRA-KEY>__<slug>.md`, e.g.
`20260420__ABC-123__add_user_email_column.md`.

Each file contains:

1. The **original generated SQL** (forward + rollback).
2. The **merged SQL** (forward + rollback) after reviewer edits.
3. A **one-line rationale** for the change from the reviewer.

The miner skill rolls these diffs into `conventions.md` and
`anti-patterns.md` on its next run, so each reviewer edit permanently
improves subsequent generations.
