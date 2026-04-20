-- JIRA:        {{JIRA_KEY}}
-- Summary:     {{SUMMARY}}
-- Author:      bot
-- Date:        {{ISO8601_DATE}}
-- Reversible:  yes
-- Engine:      {{ENGINE}}  -- TODO: pg | mysql | mssql | oracle
-- Runs in tx:  yes
--
-- Trigger phrases: "add nullable column", "add optional column".
-- Preconditions:   {{SCHEMA}}.{{TABLE}} exists; {{COLUMN}} does not.
-- Failure modes:   holds an ACCESS EXCLUSIVE lock while the ALTER runs
--                  (Postgres); keep change small.

BEGIN;

-- TODO: engine-specific syntax for IF NOT EXISTS and column type.
--   Postgres:   ALTER TABLE {{SCHEMA}}.{{TABLE}}
--                 ADD COLUMN IF NOT EXISTS {{COLUMN}} {{TYPE}};
--   MySQL 8+:   ALTER TABLE {{SCHEMA}}.{{TABLE}}
--                 ADD COLUMN {{COLUMN}} {{TYPE}};  -- no IF NOT EXISTS
--   MSSQL:      IF COL_LENGTH('{{SCHEMA}}.{{TABLE}}', '{{COLUMN}}') IS NULL
--                 ALTER TABLE {{SCHEMA}}.{{TABLE}} ADD {{COLUMN}} {{TYPE}} NULL;
--   Oracle:     (guard via USER_TAB_COLUMNS check in a PL/SQL block)

ALTER TABLE {{SCHEMA}}.{{TABLE}}
  ADD COLUMN IF NOT EXISTS {{COLUMN}} {{TYPE}};

COMMIT;
