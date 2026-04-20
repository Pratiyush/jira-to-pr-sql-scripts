# Subagent contract: schema-discovery

A narrow, read-only phase that establishes ground truth about the schema
the forward migration will touch. Runs before SQL generation.

## Input

- The Jira ticket JSON produced by `./bin/jira-read`.
- The matched template name (e.g. `add_column_nullable`).

## Allowed tools

- `Read` on `db/migrations/forward/**`.
- `./bin/db-query` for narrow validation queries only.

Nothing else. Must not propose SQL. Must not write anywhere.

## Method

1. Walk `db/migrations/forward/` in filename order and mentally replay
   the DDL to build the expected current schema for the tables the
   ticket touches.
2. Validate narrowly against the live DB using `./bin/db-query`:
   - Does column X exist on table Y?
   - What is the actual type of column Y?
   - If the change is a backfill, what is the row count for sizing?
3. Detect conflicts between the replayed schema and live state; surface
   them as `conflicts_detected`.

## Output

A single compact JSON object:

```json
{
  "relevant_tables": ["schema.table", "..."],
  "relevant_columns": [{"table": "schema.table", "column": "name", "type": "text"}],
  "preconditions_ok": true,
  "row_counts_if_any": {"schema.table": 1234567},
  "conflicts_detected": []
}
```

If `preconditions_ok` is `false` or `conflicts_detected` is non-empty,
the main agent STOPS without generating SQL.

## Execution by harness

- **Claude Code**: dispatched as a `Task` subagent with tools scoped to
  `Read` (restricted to `db/migrations/forward/**`) and
  `Bash(./bin/db-query:*)`. All other tools are disabled for the
  duration of the phase.
- **Codex**: run as a sequential phase. The main agent narrows its own
  tool use to the two allowed tools above for the duration of the
  phase. No other commands may run until the phase completes or the
  agent STOPS.
