#!/bin/bash
# reemplaza pg_hba.conf por la version de la Tarea 6 (guarda copia) y recarga
set -x
HBA=/var/lib/pgsql/16/data/pg_hba.conf
sudo cp "$HBA" "$HBA.antes_tarea6"
sudo install -o postgres -g postgres -m 600 seguridad/pg_hba_s21.conf "$HBA"
sudo -u postgres psql -c "SELECT pg_reload_conf();"
sudo -u postgres psql -c "SELECT line_number, type, database, user_name, address, auth_method, error FROM pg_hba_file_rules;"
