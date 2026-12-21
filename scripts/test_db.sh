#!/usr/bin/env bash
# Applies supabase/migrations to a throwaway database on a local Postgres
# (with a stub of Supabase's auth schema) and runs supabase/tests.
# Needs psql and a server you can create databases on; set PG* env vars.
set -euo pipefail
cd "$(dirname "$0")/.."
db="prep_club_test_$$"
createdb "$db"
trap 'dropdb --if-exists "$db"' EXIT
run() { psql -X -q -v ON_ERROR_STOP=1 -d "$db" "$@"; }
run -f supabase/tests/stub_supabase.sql
for f in supabase/migrations/*.sql; do run -f "$f"; done
for f in supabase/tests/*_test.sql; do run -f "$f"; done
