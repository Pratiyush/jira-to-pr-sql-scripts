-- JIRA:        {{JIRA_KEY}}
-- Summary:     Rollback of {{SUMMARY}}
-- Author:      bot
-- Date:        {{ISO8601_DATE}}
-- Reversible:  yes
-- Engine:      {{ENGINE}}  -- TODO: pg | mysql | mssql | oracle
-- Runs in tx:  yes
--
-- Restores the pre-forward schema by dropping the column added above.

BEGIN;

-- TODO: engine-specific syntax for IF EXISTS.
--   Postgres:   ALTER TABLE {{SCHEMA}}.{{TABLE}}
--                 DROP COLUMN IF EXISTS {{COLUMN}};
--   MySQL 8+:   ALTER TABLE {{SCHEMA}}.{{TABLE}}
--                 DROP COLUMN {{COLUMN}};         -- no IF EXISTS
--   MSSQL:      IF COL_LENGTH('{{SCHEMA}}.{{TABLE}}', '{{COLUMN}}') IS NOT NULL
--                 ALTER TABLE {{SCHEMA}}.{{TABLE}} DROP COLUMN {{COLUMN}};
--   Oracle:     (guard via USER_TAB_COLUMNS check in a PL/SQL block)

ALTER TABLE {{SCHEMA}}.{{TABLE}}
  DROP COLUMN IF EXISTS {{COLUMN}};

COMMIT;
