#!/usr/bin/env bash
set -euo pipefail

psql -X -U postgres -v ON_ERROR_STOP=1 <<'SQL'
CREATE ROLE adempiere LOGIN CREATEDB PASSWORD 'adempiere';
CREATE DATABASE idempiere WITH OWNER adempiere TEMPLATE template0 ENCODING 'UTF8';
SQL

echo "Restaurando la plantilla SQL de iDempiere."
psql -X -U adempiere -d idempiere \
    -v ON_ERROR_STOP=1 --single-transaction -q -f /bootstrap/base.sql
psql -X -U postgres -v ON_ERROR_STOP=1 \
    -c 'ALTER DATABASE idempiere SET search_path TO adempiere, public;'
echo 'Plantilla SQL restaurada.'
