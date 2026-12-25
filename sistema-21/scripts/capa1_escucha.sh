#!/bin/bash
# capa 1: PostgreSQL solo escucha en localhost y en la IP solo-anfitrion de la MV5
set -x
CONF=/var/lib/pgsql/16/data/postgresql.conf
sudo sed -i "s/^#\?listen_addresses\s*=.*/listen_addresses = 'localhost,192.168.56.102'/" "$CONF"
sudo grep -n "^listen_addresses" "$CONF"
sudo systemctl restart postgresql-16
sudo ss -ltnp | grep 5432
