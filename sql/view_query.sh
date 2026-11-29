#! /usr/bin/env bash
echo "CONSULTANDO VALORES"
sqlite3 testing.db <./query.sql
