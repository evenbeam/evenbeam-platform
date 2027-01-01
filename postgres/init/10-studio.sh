#!/bin/sh
# The databases and roles of studio-core and MLflow. Each role opens only its
# own database and is no superuser. The service postgres-roles runs this at
# every start of the stack, and it is safe to run again: it sets the
# passwords to those in secrets/, and gives the MLflow tables of an older
# release, which belonged to the superuser, to the role of MLflow.
set -eu

: "${STUDIO_DB_PASSWORD:?missing: run make keys}"
: "${MLFLOW_DB_PASSWORD:?missing: run make keys}"
export PGHOST="${PGHOST:-postgres}"
export PGUSER=mlflow
export PGPASSWORD="${POSTGRES_PASSWORD:?missing: run make keys}"

psql -q -v ON_ERROR_STOP=1 --dbname mlflow \
  -v studio="$STUDIO_DB_PASSWORD" -v mlflow="$MLFLOW_DB_PASSWORD" <<'SQL'
SELECT 'CREATE ROLE studio LOGIN' WHERE NOT EXISTS (
  SELECT FROM pg_roles WHERE rolname = 'studio') \gexec
SELECT 'CREATE ROLE mlflow_app LOGIN' WHERE NOT EXISTS (
  SELECT FROM pg_roles WHERE rolname = 'mlflow_app') \gexec
ALTER ROLE studio WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD :'studio';
ALTER ROLE mlflow_app WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD :'mlflow';

SELECT 'CREATE DATABASE studio OWNER studio' WHERE NOT EXISTS (
  SELECT FROM pg_database WHERE datname = 'studio') \gexec
REVOKE ALL ON DATABASE studio, mlflow, postgres FROM PUBLIC;
GRANT CONNECT, TEMPORARY ON DATABASE mlflow TO mlflow_app;

ALTER SCHEMA public OWNER TO mlflow_app;
-- The sequence of a column goes with its table.
SELECT format('ALTER TABLE public.%I OWNER TO mlflow_app', relname)
  FROM pg_class
  WHERE relnamespace = 'public'::regnamespace AND relkind IN ('r', 'p', 'v')
    AND relowner <> 'mlflow_app'::regrole \gexec

-- After a repair by hand, the schema can belong to the superuser.
\connect studio
ALTER SCHEMA public OWNER TO studio;
SQL
echo "The roles of studio-core and MLflow are ready."
