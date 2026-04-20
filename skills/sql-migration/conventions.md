# House SQL conventions (DBA-owned)

> Populated by the `sql-conventions-miner` skill; reviewed and signed off
> by a DBA before the runtime skill consumes it. Drafts produced by the
> miner live in place until a DBA signs the relevant section off.

## Naming

TODO — filename shape, basename sharing across forward/rollback, slug
conventions, reserved prefixes.

## Directory placement

TODO — which change types live under which subdirectory; rules for
engine-specific variants; where scratch lives.

## File header template

TODO — required fields (JIRA key, author=bot, date ISO-8601, summary,
reversible=yes|no, engine, runs_in_txn=yes|no). Header must be the
first N lines; any deviation fails the checklist.

## Transaction wrapping rules

TODO — default is single `BEGIN; ... COMMIT;`. Exceptions (e.g.
`CREATE INDEX CONCURRENTLY` on Postgres) must be documented inline in
the script header with a reason.

## Idempotency guards

TODO — required `IF [NOT] EXISTS` / `information_schema` pre-checks per
change type, per engine.

## Batch-size thresholds for backfills

TODO — row-count threshold above which backfills must be batched; the
batch size per engine; lock-time budget; retry/backoff expectations.

## Engine-specific notes

TODO — Postgres, MySQL, SQL Server, Oracle: dialect-specific idioms,
DDL concurrency flags, lock modes, tablespace hints.
