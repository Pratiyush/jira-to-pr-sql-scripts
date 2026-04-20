# Subagent contract: code-review

An independent gate that reviews the generated forward + rollback SQL
against the house conventions and checklist. Runs after
`./bin/migration-write` but before the push/MR step.

## Input

- Path to the written forward SQL file (under
  `db/migrations/forward/`).
- Path to the written rollback SQL file (under
  `db/migrations/rollback/`).
- Path to `skills/sql-migration/conventions.md`.
- Path to `skills/sql-migration/checklist.md`.

## Behaviour

- Loads the existing `sql-review` skill (independent gate).
- Sees the artifact files only — not the main agent's reasoning, not
  the Jira ticket body, not the schema-discovery output.
- Produces a verdict.

## Allowed tools

- `Read` on the four input paths plus
  `skills/sql-migration/anti-patterns.md` and
  `skills/sql-migration/templates/**`.

Nothing else. Must not write. Must not invoke any of the `bin/`
wrappers.

## Output

```json
{
  "verdict": "pass",
  "issues": []
}
```

or

```json
{
  "verdict": "fail",
  "issues": [
    {"severity": "blocker", "location": "forward.sql:12", "note": "…"},
    {"severity": "warning", "location": "rollback.sql:1",  "note": "…"}
  ]
}
```

On `fail`, the main agent revises **once** and re-runs the full
`checklist.md`. If this subagent fails a second time, STOP.

## Execution by harness

- **Claude Code**: dispatched as a `Task` subagent with tools scoped to
  `Read` on the paths above. No Bash, no Write, no Edit.
- **Codex**: run as a sequential phase. The main agent narrows its own
  tool use to `Read` on the paths above for the duration of the phase.
  The main agent does not share its prior reasoning with the review
  phase — the review sees only the files.
