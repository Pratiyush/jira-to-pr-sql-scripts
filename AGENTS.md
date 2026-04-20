# AGENTS.md

Agent policy for this repository. Codex reads this file as its native
entrypoint; Claude Code enforces the same rules via
`.claude/settings.json`. Both harnesses share the workflow and safety
contract below.

## What this repo does

Converts a Jira Data Center ticket into a **draft** GitLab MR containing
a paired forward + rollback SQL migration under `db/migrations/`. The
agent reaches Jira, the database, and GitLab **only** through the six
wrapper scripts in `bin/`. It never calls `curl`, `psql`, `glab`, or any
other network or DB client directly.

## Canonical workflow

The runtime playbook lives at **`skills/sql-migration/SKILL.md`**. Read
it in full. Do not rewrite it here — follow it step by step.

Supporting artifacts:

- `skills/sql-migration/conventions.md` — house SQL conventions (DBA-owned)
- `skills/sql-migration/checklist.md` — pre-write gate; every item must
  be satisfied
- `skills/sql-migration/templates/` — the only permitted change shapes
- `skills/sql-migration/subagents/` — phase contracts for schema
  discovery and code review

Offline / operator-run skills (not invoked per ticket):

- `skills/sql-conventions-miner/SKILL.md` — bootstraps conventions,
  templates, examples, and anti-patterns from git history.
- `skills/reverse-engineer/SKILL.md` — deeper archaeology that walks
  file → commit → MR → reviewer comments, self-reviews this repo's
  other skills, and emits drafts under `.scratch/reverse-engineer/`.

## Hard rules (no exceptions)

1. **Never execute generated SQL against any database.** Reads only, and
   only via `./bin/db-query`.
2. **Never write outside `db/migrations/forward` or
   `db/migrations/rollback`**, and only via `./bin/migration-write`.
3. **Never push to `main` or `master`.** Branches must be
   `feature/<JIRA-KEY>-<slug>`.
4. **Open MRs as draft only.** Use `./bin/gitlab-mr` — never invoke
   `glab` directly.
5. **If the ticket is ambiguous or no template matches, STOP.** Do not
   freestyle SQL.
6. **If rollback cannot be byte-identical, emit `IRREVERSIBLE: <reason>`**
   at the top of the rollback file and STOP for a human override.
7. **The only permitted Jira write is the transition To Do → In
   Progress** via `./bin/jira-transition`.
8. **All external calls go through `bin/`.** If a needed wrapper is
   missing, STOP and surface the gap. Never substitute a raw command.

## Approved commands

Only these commands are allowed:

- `./bin/jira-read <ISSUE-KEY>`
- `./bin/jira-transition <ISSUE-KEY> "In Progress"`
- `./bin/db-query <sql>` — read-only queries, narrow validation
- `./bin/migration-write forward|rollback <filename> <content-path>`
- `./bin/gitlab-mr <title> <description-file>`
- `./bin/gitlab-read <mr-view|mr-diff|mr-comments|mr-for-commit|commit-view> <arg>` — read-only GitLab (used by the `reverse-engineer` skill)
- `git checkout -b feature/<KEY>-<slug>`
- `git add db/migrations/**`
- `git commit -m "<KEY>: <summary>"`
- `git push origin feature/<KEY>-<slug>`
- `git status`, `git diff`, `git log`, `git rev-parse`, `git branch`
- `sqlfluff lint <file>`

## Denylist (must refuse)

- Any network client: `curl`, `wget`, `http`, `httpie`, `ssh`, `scp`,
  `sftp`, `rsync`, `nc`, `netcat`, `ftp`
- Any direct DB client: `psql`, `mysql`, `mysqldump`, `sqlcmd`,
  `sqlplus`, `mongo`, `mongosh`, `redis-cli`
- Direct GitLab/GitHub clients: `glab` (outside `bin/gitlab-mr`), `gh`
- Cloud CLIs: `aws`, `gcloud`, `az`, `docker`, `kubectl`
- Destructive git: `git push origin main|master`, `git push --force`,
  `git push -f`, `git reset --hard`, `git checkout main|master`
- Direct edits to `db/migrations/**`, `bin/**`, `.claude/**`,
  `.codex/**`, or this `AGENTS.md`

## Execution in Codex

- Codex runs inside the sandbox defined by `.codex/config.toml`:
  `sandbox_mode = "workspace-write"`, network access is **off**, and
  only `db/migrations` and `.scratch` are writable roots. Even a
  jailbroken agent cannot reach Jira, the DB, or GitLab from inside the
  sandbox.
- The wrappers in `bin/` execute in the approval-gated process space
  (outside the network-off sandbox) and are the only path to external
  systems.
- The two subagent contracts in `skills/sql-migration/subagents/` run as
  sequential phases: the main agent narrows its own tool use to the
  contract's allowed list for the duration of each phase.

## Execution in Claude Code

- Claude Code enforces the same allowlist/denylist via
  `.claude/settings.json`.
- Subagent contracts run as dispatched Task subagents with their tool
  set scoped to the contract.

## Audit trail

Every wrapper appends one JSON line per invocation to
`~/.local/state/sql-skill/audit.jsonl`. Review with:

```sh
jq -c . ~/.local/state/sql-skill/audit.jsonl
```
