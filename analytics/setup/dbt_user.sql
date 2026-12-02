-- Creates dbt_user for the Directus database.
-- dbt_user can read the Directus tables used as dbt sources, owns the analytics schema,
-- and may create tables in public (the dbt_* marts that Directus reads as collections).
-- It can only alter or drop tables it created itself, never the Directus tables.
--
-- Run as the directus superuser (re-runnable):
--   docker exec -i directus-db psql -U directus -d directus < analytics/setup/dbt_user.sql
-- The password is read from the DBT_DB_PASSWORD environment variable.

\set ON_ERROR_STOP on

\getenv dbt_password DBT_DB_PASSWORD
\if :{?dbt_password}
\else
  DO $$ BEGIN RAISE EXCEPTION 'DBT_DB_PASSWORD is not set'; END $$;
\endif

-- Role: a plain login role without any special rights
SELECT 'CREATE ROLE dbt_user LOGIN'
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_user') \gexec
ALTER ROLE dbt_user LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS
  PASSWORD :'dbt_password';
GRANT CONNECT ON DATABASE directus TO dbt_user;

-- own schema to write staging models
CREATE SCHEMA IF NOT EXISTS analytics AUTHORIZATION dbt_user;

-- public: create own tables (marts) and read only the Directus tables used as dbt sources.
-- Altering or dropping a table requires owning it, so dbt_user can only change the tables it created.
GRANT USAGE, CREATE ON SCHEMA public TO dbt_user;

-- Tables used as sources in models/staging/directus/_directus__sources.yml.
-- Keep this list in sync when adding a source.
GRANT SELECT ON
  memberships,
  memberships_coshoppers,
  memberships_memberships_coshoppers,
  memberships_memberships_coshoppers_1,
  memberships_shifts_categories,
  memberships_shifts_skills,
  milaccess_log,
  shifts_absences,
  shifts_assignments,
  shifts_categories,
  shifts_holidays_public,
  shifts_logs,
  shifts_shifts,
  shifts_skills
TO dbt_user;

-- directus_users: all columns except secrets
-- (password hashes, static tokens, TFA secrets, SSO tokens (auth_data), and IBANs).
-- New columns in directus_users are not readable until the script is re-run.
SELECT format(
  'GRANT SELECT (%s) ON directus_users TO dbt_user',
  string_agg(quote_ident(column_name), ', ' ORDER BY ordinal_position)
)
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'directus_users'
  AND column_name NOT IN ('password', 'token', 'tfa_secret', 'auth_data', 'payments_account_iban') \gexec
