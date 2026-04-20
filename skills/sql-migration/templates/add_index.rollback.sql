-- JIRA:        {{JIRA_KEY}}
-- Summary:     Rollback of {{SUMMARY}}
-- Author:      bot
-- Date:        {{ISO8601_DATE}}
-- Reversible:  yes
-- Engine:      {{ENGINE}}  -- TODO: pg | mysql | mssql | oracle
-- Runs in tx:  no  -- TODO: Postgres DROP INDEX CONCURRENTLY cannot run inside a tx
--
-- Drops the index created by the forward migration.

-- TODO: engine-specific concurrency flag.
--   Postgres:   DROP INDEX CONCURRENTLY IF EXISTS {{SCHEMA}}.{{INDEX_NAME}};
--   MySQL 8+:   DROP INDEX {{INDEX_NAME}} ON {{SCHEMA}}.{{TABLE}}
--                 ALGORITHM=INPLACE, LOCK=NONE;
--   MSSQL:      DROP INDEX {{INDEX_NAME}} ON {{SCHEMA}}.{{TABLE}}
--                 WITH (ONLINE = ON);
--   Oracle:     DROP INDEX {{SCHEMA}}.{{INDEX_NAME}};

DROP INDEX IF EXISTS {{SCHEMA}}.{{INDEX_NAME}};
