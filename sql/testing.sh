#! /usr/bin/env bash

file="./testing.db"

if [[ -f "$file" ]]; then
  rm "$file"
  echo "Deleted $file"
  touch testing.db
fi

echo "CREANDO BASE DE DATOS"
sqlite3 testing.db <base.sql
# echo "INSERTANDO VALORES"
# sqlite3 testing.db <./insert_testing.sql
# echo "CONSULTANDO VALORES"
# sqlite3 testing.db <./query.sql
