#!/bin/sh
# Run once, disconnected from the network and only against a fresh volume.
set -eu
umask 077
: "${POSTGRES_PASSWORD:?Set a strong database password}"
: "${POSTGRES_USER:=roastnode}"
: "${POSTGRES_DB:=roastnode_production}"
export POSTGRES_USER POSTGRES_DB
if [ "$PGDATA" != /var/lib/postgresql/data ] || [ -e "$PGDATA/PG_VERSION" ]; then
  echo "Refusing to initialize an existing or unexpected cluster" >&2
  exit 1
fi
initdb --username=postgres --encoding=UTF8 --locale=en_US.utf8 --locale-provider=libc \
  --auth-local=peer --auth-host=scram-sha-256 --data-checksums
printf '%s\n' 'host all all all scram-sha-256' >> "$PGDATA/pg_hba.conf"
pg_ctl -w -o "-c listen_addresses='' -c unix_socket_directories=/var/run/postgresql -c jit=off" start
trap 'pg_ctl -w -m fast stop' EXIT
psql -X -v ON_ERROR_STOP=1 -d postgres <<'SQL'
\getenv role POSTGRES_USER
\getenv pass POSTGRES_PASSWORD
\getenv primary_db POSTGRES_DB
SET log_statement = 'none';
SET log_min_error_statement = 'panic';
CREATE ROLE :"role" LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION PASSWORD :'pass';
CREATE DATABASE :"primary_db" OWNER :"role";
CREATE DATABASE roastnode_production_queue OWNER :"role";
CREATE DATABASE roastnode_production_cache OWNER :"role";
CREATE DATABASE roastnode_production_cable OWNER :"role";
SQL
