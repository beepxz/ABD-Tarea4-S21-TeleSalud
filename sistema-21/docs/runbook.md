# Runbook · S21 TeleSalud

## MV5 · MongoDB (CentOS Stream 9)
| Tarea | Comando |
|---|---|
| Ver estado | `systemctl status mongod --no-pager` |
| Iniciar / detener / reiniciar | `sudo systemctl start mongod` · `sudo systemctl stop mongod` · `sudo systemctl restart mongod` |
| Ver errores recientes | `sudo journalctl -u mongod -n 50 --no-pager` y `sudo tail -n 50 /var/log/mongodb/mongod.log` |
| ¿Dónde escucha? | `sudo ss -ltnp \| grep 27017` (debe mostrar 127.0.0.1, 10.0.2.4 y 192.168.56.102, nunca 0.0.0.0) |
| Firewall | `sudo firewall-cmd --list-all` (reglas rich por red de origen) |
| SELinux | `getenforce` (debe decir Enforcing) |
| Prueba rápida | `mongosh "mongodb://192.168.56.102:27017/?directConnection=true&tls=true&tlsAllowInvalidCertificates=true" -u <usuario> --authenticationDatabase admin` |

## MV1 · SQL Server (Windows Server 2022)
| Tarea | Comando |
|---|---|
| Ver estado | `Get-Service MSSQLSERVER, SQLSERVERAGENT` o en SSMS: `SELECT * FROM sys.dm_server_services` |
| Iniciar / detener | `Start-Service MSSQLSERVER` · `Stop-Service MSSQLSERVER` (PowerShell como administrador) |
| Ver errores | SSMS → Administración → Registros de SQL Server, o `EXEC sp_readerrorlog 0, 1` |
| ¿Dónde escucha? | `netstat -ano \| findstr 1433` |
| Firewall | `Get-NetFirewallRule -DisplayName "SQL*" \| Get-NetFirewallAddressFilter` |
| Si cambia la IP (APIPA 169.254.x) | `netsh interface ip set address name="Ethernet 2" static 192.168.56.101 255.255.255.0` |
