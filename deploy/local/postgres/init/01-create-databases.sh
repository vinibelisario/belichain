#!/usr/bin/env bash
# Creates one database and one dedicated role per service.
# Runs only once, when the postgres-data volume is empty (first boot).
set -euo pipefail

create_db() {
  local db="$1" user="$2" password="$3"
  echo "Creating role '${user}' and database '${db}'"
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
    -v db="$db" -v usr="$user" -v pwd="$password" <<-'SQL'
    CREATE ROLE :"usr" LOGIN PASSWORD :'pwd';
    CREATE DATABASE :"db" OWNER :"usr";
    REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
SQL
}

create_db "$ACCOUNT_DB_NAME" "$ACCOUNT_DB_USER" "$ACCOUNT_DB_PASSWORD"
create_db "$ENGINE_DB_NAME"  "$ENGINE_DB_USER"  "$ENGINE_DB_PASSWORD"