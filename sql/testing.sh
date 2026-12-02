#! /usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
file="$SCRIPT_DIR/eco.db"

if [[ -f "$file" ]]; then
  rm "$file"
  echo "Deleted $file"
fi

echo "CREANDO BASE DE DATOS"
sqlite3 "$file" < "$SCRIPT_DIR/base.sql"
echo "INSERTANDO BASE.SQL"
# echo "INSERTANDO VALORES"
# sqlite3 testing.db <./insert_testing.sql
# echo "CONSULTANDO VALORES"
# sqlite3 testing.db <./query.sql
