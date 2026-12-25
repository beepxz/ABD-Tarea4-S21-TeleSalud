#!/bin/bash
# capa 2: pg_hba.conf solo deja entrar a s21_app, a la base telesalud y desde el anfitrion
set -x
HBA=/var/lib/pgsql/16/data/pg_hba.conf
LINEA="host    telesalud    s21_app    192.168.56.1/32    scram-sha-256"
sudo grep -q "^host    telesalud    s21_app" "$HBA" || echo "$LINEA" | sudo tee -a "$HBA" > /dev/null
sudo grep -v "^#" "$HBA" | grep -v "^$"
sudo -u postgres psql -c "SELECT pg_reload_conf();"
sudo -u postgres psql -c "SELECT line_number, type, database, user_name, address, auth_method FROM pg_hba_file_rules;"
