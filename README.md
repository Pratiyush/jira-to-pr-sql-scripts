# jira-to-pr-sql-scripts

An agent skill repository that turns a Jira Data Center ticket into a
**draft** GitLab MR containing a paired forward + rollback SQL
migration under `db/migrations/`. The agent reaches Jira, the database,
and GitLab **only** through the five wrapper scripts in `bin/`. Raw
`curl`, `psql`, and `glab` are denied.

## Layout

```
.
├── AGENTS.md                      # Codex entrypoint (policy, denylist)
├── README.md                      # this file
├── .claude/settings.json          # Claude Code permissions
├── .codex/config.toml             # Codex sandbox (network off)
├── bin/                           # the only external-access path
│   ├── jira-read                  # read one Jira issue
│   ├── jira-transition            # To Do -> In Progress, nothing else
│   ├── db-query                   # read-only SQL, fail-closed
│   ├── migration-write            # write under db/migrations/** only
│   ├── gitlab-mr                  # open a draft MR, nothing else
│   └── gitlab-read                # read-only GitLab (MR + commit lookup)
├── config/env.example             # envs the wrappers require
├── db/migrations/
│   ├── forward/                   # written only via migration-write
│   └── rollback/                  # written only via migration-write
└── skills/
    ├── sql-migration/             # runtime skill
    │   ├── SKILL.md               # workflow (harness-neutral body)
    │   ├── conventions.md         # DBA-owned house rules
    │   ├── checklist.md           # pre-write gate
    │   ├── anti-patterns.md       # failures distilled from history
    │   ├── templates/             # permitted change shapes
    │   ├── examples/              # canonical + post-merge diffs
    │   └── subagents/             # phase contracts
    ├── sql-conventions-miner/     # offline bootstrap skill
    │   └── SKILL.md
    └── reverse-engineer/          # deeper archaeology + self-review
        └── SKILL.md
```

## Supported agent harnesses

Both Claude Code and OpenAI Codex consume the same workflow and safety
contract. The adapters are thin:

| Concern | Claude Code | Codex |
|---|---|---|
| Entrypoint | `skills/sql-migration/SKILL.md` (autoloaded from frontmatter) | `AGENTS.md` (root) + points at SKILL.md |
| Permissions | `.claude/settings.json` allow/deny | `.codex/config.toml` sandbox (`workspace-write`, `network_access = false`) + `AGENTS.md` prose policy |
| Subagents | `Task` dispatch with scoped tools | Sequential phases; main agent narrows its own tool use per phase contract |
| Safety floor | `bin/` wrappers (agent-agnostic) | `bin/` wrappers (agent-agnostic) |

## The four safety layers

1. **Harness denylist.** `.claude/settings.json` and `AGENTS.md` deny
   every network/DB/cloud client by name. `.codex/config.toml` sets
   `network_access = false` inside the sandbox.
2. **Wrapper-internal checks.** Each of the five `bin/` scripts refuses
   bad input (key regex, https-only, read-only token checks, stacked
   statements, path containment, size/CRLF caps) and passes secrets
   via curl config on stdin (never argv).
3. **Draft-only MRs.** `bin/gitlab-mr` forces `--draft`, rejects main/
   master, and requires the title to start with a JIRA key.
4. **Humans merge.** The agent stops at the draft MR. A human reviews,
   edits if needed, marks ready, and merges.

## Branch and filename conventions

- Branches: `feature/<JIRA-KEY>-<slug>`.
- Migrations: `<YYYYMMDDhhmmss>__<JIRA-KEY>__<slug>.sql` (forward and
  rollback share the basename, differ only by directory).
- MR titles: `<JIRA-KEY>: <summary>`.

## Audit log

Every wrapper appends one JSON line per invocation to
`~/.local/state/sql-skill/audit.jsonl` with `ts`, `tool`, inputs
(hashed where sensitive), `status`, and `parent_pid`. View with:

```sh
jq -c . ~/.local/state/sql-skill/audit.jsonl
```

## Getting started

1. **Fill env.** Copy `config/env.example` into your secret store,
   populate it, and `source` it before the agent starts.
2. **Provision bot creds.** A Jira PAT scoped to read + `To Do → In
   Progress` transitions on `$JIRA_PROJECT_KEY`. A DB user with
   `SELECT`-only grants. A GitLab bot with MR-open rights on the repo.
3. **Pick a DB client.** `bin/db-query` ships with `psql`. Edit it to
   `sqlplus` / `sqlcmd` / `mysql` per target engine, preserving the
   guardrails (read-only SET, statement_timeout, output caps).
4. **Run the miner.** Once, against a full clone of the migrations
   repo, to fill `conventions.md`, `templates/`, `examples/`, and
   `anti-patterns.md`. DBA reviews the draft.
5. **(Optional) Run `reverse-engineer`.** Deeper archaeology that
   walks commit → MR → reviewer-comment trails and produces a
   `coding-standards.md` draft, plus a structured self-review of the
   runtime skill's SKILL.md / checklist / templates with citations.
   All outputs land under `.scratch/reverse-engineer/` as drafts.
6. **Pilot on one ticket.** Feed the agent a low-risk ticket key and
   walk the resulting draft MR end to end before turning the skill on
   broadly.

## Hard rules (repeated so they don't get lost)

1. Never execute generated SQL against any database.
2. Never write outside `db/migrations/{forward,rollback}`.
3. Never push to `main`/`master`.
4. Always open MRs as draft.
5. Ambiguous ticket or no template match → STOP.
6. Non-byte-identical rollback → emit `IRREVERSIBLE: <reason>` and STOP.
7. Only permitted Jira write is `To Do → In Progress`.
8. All external calls go through `bin/`. Missing wrapper → STOP.
