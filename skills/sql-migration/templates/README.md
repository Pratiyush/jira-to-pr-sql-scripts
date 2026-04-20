# Templates

The runtime skill will only generate SQL for change types that have a
matching template here. If a ticket does not match any template, the
agent **must** STOP and surface the gap. This is by design — unmatched
change types require DBA review before a template is added.

## How to add a new template

1. Write a paired `<type>.forward.sql` and `<type>.rollback.sql`. Both
   files share placeholders for the header fields and the change body.
2. Add a short header comment to each template describing:
   - the trigger phrases that classify into this template (e.g.
     "add nullable column", "backfill to default"),
   - preconditions (table/column must exist, row count caps, engine),
   - known failure modes (lock waits, concurrency flags, size limits).
3. Add one annotated example under `../examples/` showing a fully
   filled-in version of the template against a real (or realistic)
   ticket, with a short note on why the fields are set that way.
4. DBA review → merge.

## Why classification can fail

Any change type outside this set must cause classification failure;
that's the intended safety net. A missing template is a signal to
expand the template library, not to freestyle SQL.
