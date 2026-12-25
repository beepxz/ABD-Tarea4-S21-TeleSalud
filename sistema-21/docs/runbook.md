# Runbook · S21 TeleSalud

## MV5 · PostgreSQL 16 (CentOS Stream 9) — SGBD de esta práctica
| Tarea | Comando |
|---|---|
| Ver estado | `systemctl status postgresql-16 --no-pager` |
| Iniciar / detener / reiniciar | `sudo systemctl start postgresql-16` · `sudo systemctl stop postgresql-16` · `sudo systemctl restart postgresql-16` |
| Recargar configuración sin cortar sesiones | `sudo -u postgres psql -c "SELECT pg_reload_conf();"` |
| Ver errores recientes | `sudo journalctl -u postgresql-16 -n 50 --no-pager` y `sudo tail -n 50 /var/lib/pgsql/16/data/log/postgresql-*.log` |
| ¿Dónde escucha? | `sudo ss -ltnp \| grep 5432` (debe salir 127.0.0.1 y 192.168.56.102, nunca 0.0.0.0) |
| Reglas de acceso cargadas | `sudo -u postgres psql -c "SELECT * FROM pg_hba_file_rules;"` |
| Firewall | `sudo firewall-cmd --zone=public --list-rich-rules` |
| SELinux | `getenforce` (debe decir Enforcing) |
| Prueba desde el anfitrión | DBeaver: 192.168.56.102:5432, base telesalud, usuario s21_app |

### Diagnóstico rápido
- `Connection refused` desde el anfitrión → revisar `ss` (escucha) y `firewall-cmd` (capa 3).
- `no hay una línea en pg_hba.conf` → la conexión llegó pero no hay regla para ese usuario/base/origen (capa 2). Es lo esperado para `postgres` o para otra base.
- `fe_sendauth: no password supplied` / `la autentificación password falló` → falta `\password s21_app` o la clave es otra.

## MV5 · MongoDB 8.0 (otro motor del S21)
| Tarea | Comando |
|---|---|
| Estado / reinicio | `systemctl status mongod --no-pager` · `sudo systemctl restart mongod` |
| Errores | `sudo journalctl -u mongod -n 50 --no-pager` |
| Escucha | `sudo ss -ltnp \| grep 27017` |

## MV1 · SQL Server 2025 (Windows Server 2022)
| Tarea | Comando |
|---|---|
| Ver estado | `Get-Service MSSQLSERVER, SQLSERVERAGENT` |
| Iniciar / detener | `Start-Service MSSQLSERVER` · `Stop-Service MSSQLSERVER` (PowerShell como administrador) |
| Ver errores | `EXEC sp_readerrorlog 0, 1` en SSMS |
| ¿Dónde escucha? | `netstat -ano \| findstr 1433` |
