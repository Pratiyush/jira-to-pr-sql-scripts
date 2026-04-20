-- JIRA:        {{JIRA_KEY}}
-- Summary:     {{SUMMARY}}
-- Author:      bot
-- Date:        {{ISO8601_DATE}}
-- Reversible:  yes
-- Engine:      {{ENGINE}}  -- TODO: pg | mysql | mssql | oracle
-- Runs in tx:  no  -- TODO: Postgres CONCURRENTLY cannot run inside a tx
--
-- Trigger phrases: "add index", "create index", "cover query with index".
-- Preconditions:   {{SCHEMA}}.{{TABLE}} exists; {{INDEX_NAME}} does not.
-- Failure modes:   non-CONCURRENTLY index builds take AccessExclusive
--                  locks on Postgres; MySQL's ALGORITHM=INPLACE may
--                  still block writes for some column types.

-- TODO: engine-specific concurrency flag.
--   Postgres:   CREATE INDEX CONCURRENTLY IF NOT EXISTS {{INDEX_NAME}}
--                 ON {{SCHEMA}}.{{TABLE}} ({{COLUMNS}});  -- NOT in a tx
--   MySQL 8+:   CREATE INDEX {{INDEX_NAME}}
--                 ON {{SCHEMA}}.{{TABLE}} ({{COLUMNS}})
--                 ALGORITHM=INPLACE, LOCK=NONE;
--   MSSQL:      CREATE INDEX {{INDEX_NAME}}
--                 ON {{SCHEMA}}.{{TABLE}} ({{COLUMNS}})
--                 WITH (ONLINE = ON);
--   Oracle:     CREATE INDEX {{INDEX_NAME}}
--                 ON {{SCHEMA}}.{{TABLE}} ({{COLUMNS}}) ONLINE;

CREATE INDEX IF NOT EXISTS {{INDEX_NAME}}
  ON {{SCHEMA}}.{{TABLE}} ({{COLUMNS}});
