# sistema-21 · TeleSalud S21 (Expediente de telemedicina)

Cómo reconstruir la base del sistema en PostgreSQL 16 (MV5, CentOS Stream 9) usando solo este repositorio.

## Requisitos
- MV5 con CentOS Stream 9 y PostgreSQL 16 instalado desde PGDG (servicio `postgresql-16`).
- Red solo-anfitrión: MV5 = 192.168.56.102, anfitrión = 192.168.56.1.

## Pasos
1. Descargar el repositorio en la MV5:
   ```bash
   git clone https://github.com/beepxz/ABD-Tarea4-S21-TeleSalud.git
   cd ABD-Tarea4-S21-TeleSalud/sistema-21
   ```
2. Configurar las tres capas, una a la vez:
   ```bash
   bash scripts/capa1_escucha.sh
   bash scripts/capa2_hba.sh
   bash scripts/capa3_firewall.sh
   ```
3. Crear el usuario y la base:
   ```bash
   sudo -u postgres psql -v ON_ERROR_STOP=1 -f sql/00_rol_y_base.sql
   ```
4. Crear las tablas y cargar los datos:
   ```bash
   psql -h localhost -U s21_app -d telesalud -v ON_ERROR_STOP=1 -f sql/01_esquema.sql
   psql -h localhost -U s21_app -d telesalud -v ON_ERROR_STOP=1 -f sql/02_datos_sinteticos.sql
   psql -h localhost -U s21_app -d telesalud -f sql/03_conteos.sql
   ```

## Conteos esperados
| Tabla | Filas |
|---|---|
| convenio | 4 |
| medico | 6 |
| paciente | 1000 |
| cita | 5000 |
| bitacora_inasistencia | 1000 |
| facturacion.factura | 3000 |
| facturacion.pago | 2000 |

## Estructura
```
sistema-21/
 README.md
 .gitignore
 sql/00_rol_y_base.sql        usuario s21_app y base telesalud
 sql/01_esquema.sql           7 tablas con PK, FK, UNIQUE, CHECK e índices
 sql/02_datos_sinteticos.sql  datos inventados con generate_series
 sql/03_conteos.sql           conteo por tabla
 scripts/capa1_escucha.sh     listen_addresses
 scripts/capa2_hba.sh         línea de pg_hba.conf
 scripts/capa3_firewall.sh    firewalld por red de origen
 config/postgresql.fragmento.conf, config/pg_hba.fragmento.conf, config/firewalld-postgresql.txt
 config/sqlserver/, config/mongodb/   configuración de los otros motores del S21
 sqlserver/                   scripts de la base del S21 en SQL Server (MV1)
 docs/ficha.md  docs/runbook.md
```
