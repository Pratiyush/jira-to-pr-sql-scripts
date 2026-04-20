# Pre-write checklist

Every item must be satisfied before calling `./bin/migration-write`. If
any item cannot be satisfied, STOP.

- [ ] Filenames match the convention; forward and rollback share the
      same basename.
- [ ] Header comment present with: JIRA key, author=bot, date, summary,
      reversible=yes|no.
- [ ] Forward is wrapped in a single transaction unless the operation
      forbids it (if not, the header must document why).
- [ ] Idempotency guards applied per `conventions.md`.
- [ ] Rollback restores schema **byte-identical** OR the file is marked
      `IRREVERSIBLE: <reason>` at the top and the workflow has STOPPED
      for human override.
- [ ] `sqlfluff lint` passes on both files.
- [ ] For backfills: row count obtained from `./bin/db-query` is
      recorded in the header; the script is batched if the count
      exceeds the threshold in `conventions.md`.
- [ ] No literal secrets, hostnames, or environment-specific
      identifiers (URLs, IPs, absolute paths, service account names).
- [ ] MR title starts with the JIRA key; the description links the
      ticket.
