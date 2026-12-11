#!/usr/bin/env bash
# Aplica las migraciones de postgres/*.sql a la base indicada en DATABASE_URL,
# en orden y una sola vez cada una (se registran en la tabla schema_migrations).
#
#   DATABASE_URL=postgresql://... ./scripts/migrate.sh             # aplica pendientes
#   DATABASE_URL=postgresql://... ./scripts/migrate.sh --baseline  # marca todas como aplicadas
#                                                                   # (para una BD que ya las tiene)
set -euo pipefail

: "${DATABASE_URL:?Define DATABASE_URL con la cadena de conexión de PostgreSQL}"
DIR="$(cd "$(dirname "$0")/.." && pwd)/postgres"
PSQL=(psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -q -X)

"${PSQL[@]}" -c "CREATE TABLE IF NOT EXISTS schema_migrations (
    filename   TEXT PRIMARY KEY,
    applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);"

for file in "$DIR"/[0-9][0-9]-*.sql; do
    name="$(basename "$file")"
    if [ "$("${PSQL[@]}" -tAc "SELECT 1 FROM schema_migrations WHERE filename = '$name'")" = "1" ]; then
        echo "= $name (ya aplicada)"
        continue
    fi
    if [ "${1:-}" = "--baseline" ]; then
        echo "~ $name (marcada como aplicada)"
    else
        echo "+ aplicando $name"
        "${PSQL[@]}" -f "$file"
    fi
    "${PSQL[@]}" -c "INSERT INTO schema_migrations (filename) VALUES ('$name');"
done

echo "Migraciones al día."
