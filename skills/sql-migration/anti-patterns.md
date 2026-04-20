# Anti-patterns distilled from git history

> Populated by the `sql-conventions-miner` skill. Each entry cites the
> commit SHA(s) of the original mistake and the revert/hotfix that
> caught it. Entries are reviewed by a DBA before the runtime skill
> consumes them.

TODO — examples of the expected shape:
- Anti-pattern: drop-then-recreate index without `CONCURRENTLY`
  (Postgres). Commits: `<sha>` introduced, `<sha>` reverted, `<sha>`
  hotfix.
- Anti-pattern: backfill without batching on a table > threshold.
  Commits: `<sha>` introduced, `<sha>` reverted.
- Anti-pattern: `NOT NULL` column added without a default on a
  non-empty table. Commits: `<sha>` …
