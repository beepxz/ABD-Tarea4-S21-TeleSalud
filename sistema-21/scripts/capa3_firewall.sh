#!/bin/bash
# capa 3: firewalld abre postgresql solo para la red del laboratorio; SELinux sigue en Enforcing
set -x
sudo firewall-cmd --permanent --zone=public --add-rich-rule='rule family="ipv4" source address="192.168.56.0/24" service name="postgresql" accept'
sudo firewall-cmd --reload
sudo systemctl restart postgresql-16
sudo firewall-cmd --zone=public --list-rich-rules
getenforce
sudo ss -ltnp | grep 5432
