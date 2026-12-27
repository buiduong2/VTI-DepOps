#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

configure_environment "${1:-local}"

require_command kubectl
require_context

require_file "database/seed/lacdau-seed.dump"

DUMP_FILE="$ROOT_DIR/database/seed/lacdau-seed.dump"
POD_NAME="postgres-0"
DB_NAME="lacdau"

log "Waiting for PostgreSQL"

kubectl wait \
  --namespace "$NAMESPACE" \
  --for=condition=Ready \
  "pod/$POD_NAME" \
  --timeout=120s

log "Checking existing database tables"

TABLE_COUNT=$(kubectl exec \
  --namespace "$NAMESPACE" "$POD_NAME" -- \
  sh -ec '
    export PGPASSWORD="$(cat "$POSTGRES_PASSWORD_FILE")"

    psql -h 127.0.0.1 -U postgres -d "$1" \
      -v ON_ERROR_STOP=1 -Atc \
      "SELECT count(*) FROM pg_tables WHERE schemaname = '\''public'\'';"
  ' sh "$DB_NAME")

if [[ "$TABLE_COUNT" != "0" ]]; then
  fail "Database already contains tables. Restore aborted."
fi

log "Restoring database: $DB_NAME"

kubectl exec -i \
  --namespace "$NAMESPACE" "$POD_NAME" -- \
  sh -ec '
    export PGPASSWORD="$(cat "$POSTGRES_PASSWORD_FILE")"

    exec pg_restore \
      --host=127.0.0.1 \
      --username=postgres \
      --dbname="$1" \
      --no-owner \
      --no-privileges \
      --exit-on-error \
      --single-transaction
  ' sh "$DB_NAME" < "$DUMP_FILE"

log "Database restoration completed"
