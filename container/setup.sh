#!/usr/bin/env bash
# =============================================================
# baseFunds — uruchomienie sandboxa SQL Server i załadowanie
# schematu + procedur + danych. Idempotentne: baza baseFunds jest
# odtwarzana od zera przy każdym uruchomieniu.
#
# Wymagania: Docker (z wtyczką compose). Nic poza tym — sqlcmd
# bierzemy z wnętrza kontenera.
#
# Użycie:
#   ./setup.sh
#   SA_PASSWORD='Twoje!Haslo1' ./setup.sh
# =============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export SA_PASSWORD="${SA_PASSWORD:-baseFunds!2026}"
DB="baseFunds"
SVC="sql"
SQLCMD="/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P ${SA_PASSWORD} -C -No"

echo ">> Startuję SQL Server (docker compose up -d)…"
docker compose up -d

echo ">> Czekam, aż serwer przyjmie połączenia…"
for i in $(seq 1 60); do
  if docker compose exec -T "$SVC" $SQLCMD -Q "SELECT 1" >/dev/null 2>&1; then
    echo ">> Serwer gotowy."
    break
  fi
  if [ "$i" -eq 60 ]; then
    echo "!! Serwer nie wstał w 60 s. Sprawdź: docker compose logs $SVC" >&2
    exit 1
  fi
  sleep 1
done

echo ">> Tworzę bazę $DB od zera…"
docker compose exec -T "$SVC" $SQLCMD -Q \
  "IF DB_ID(N'$DB') IS NOT NULL BEGIN ALTER DATABASE [$DB] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$DB]; END; CREATE DATABASE [$DB];"

# Pliki listujemy po stronie hosta (../db), a do sqlcmd podajemy ścieżkę
# wewnątrz kontenera (/db) — katalog ../db jest tam zamontowany.
run_phase () {
  local label="$1" dir="$2"
  echo ">> $label"
  for f in "$SCRIPT_DIR/../db/$dir"/*.sql; do
    local name; name=$(basename "$f")
    echo "   - $name"
    docker compose exec -T "$SVC" $SQLCMD -d "$DB" -i "/db/$dir/$name"
  done
}

run_phase "Tworzę schemat (db/schema)…"    "schema"
run_phase "Tworzę procedury (db/procs)…"   "procs"
run_phase "Ładuję dane (db/seed)…"         "seed"

cat <<EOF

==============================================================
 baseFunds gotowe.
   Host:     localhost,1433
   Login:    sa
   Hasło:    $SA_PASSWORD   (zmień przez SA_PASSWORD=… ./setup.sh)
   Baza:     $DB

 Szybki test z hosta:
   docker compose exec sql /opt/mssql-tools18/bin/sqlcmd \\
     -S localhost -U sa -P '$SA_PASSWORD' -C -No \\
     -d $DB -Q "SELECT COUNT(*) AS Funds FROM dbo.Fund;"

 Zatrzymanie / sprzątanie:
   docker compose down            # zatrzymaj
   docker compose down -v         # zatrzymaj i usuń wolumeny
==============================================================
EOF
