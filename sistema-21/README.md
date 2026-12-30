# sistema-21 · TeleSalud S21 (Expediente de telemedicina)

Cómo reconstruir la base del sistema en PostgreSQL 16 (MV5, CentOS Stream 9) usando solo este repositorio.

## Requisitos
- MV5 con CentOS Stream 9 y PostgreSQL 16 instalado desde PGDG (servicio `postgresql-16`, ver `docs/runbook.md`).
  En CentOS Stream el repo PGDG usa `$releasever_minor`, que Stream no define; hay que fijar la versión menor una vez:
  `sudo sed -i 's/rhel-$releasever_major.$releasever_minor/rhel-9.9/' /etc/yum.repos.d/pgdg-redhat-all.repo`
- Red solo-anfitrión: MV5 = 192.168.56.102, anfitrión = 192.168.56.1.
- Usuario con sudo en la MV5.

## Pasos
1. Instalar git y descargar el repositorio en la MV5:
   ```bash
   sudo dnf install -y git
   git clone https://github.com/beepxz/ABD-Tarea4-S21-TeleSalud.git
   cd ABD-Tarea4-S21-TeleSalud/sistema-21
   ```
2. Configurar las tres capas, una a la vez:
   ```bash
   bash scripts/capa1_escucha.sh
   bash scripts/capa2_hba.sh
   bash scripts/capa3_firewall.sh
   ```
3. Crear el usuario y la base, y ponerle contraseña (la escribe el administrador, no va en Git):
   ```bash
   sudo -u postgres psql -v ON_ERROR_STOP=1 -f sql/00_rol_y_base.sql
   sudo -u postgres psql -c '\password s21_app'
   ```
   Opcional, para no escribir la clave en cada script: crear `~/.pgpass` (está en `.gitignore`):
   ```bash
   read -s -p "Clave de s21_app: " P; echo
   echo "localhost:5432:telesalud:s21_app:$P" > ~/.pgpass; chmod 600 ~/.pgpass; unset P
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

## Correcciones al README después de la prueba de la fase 6
La base se reconstruyó en la MV5 restaurada desde la instantánea `antes-de-la-base-pg16` siguiendo solo este archivo. Faltaba:
1. Instalar git: la MV limpia no lo trae (`bash: git: instrucción no encontrada`).
2. Poner la contraseña de `s21_app` con `\password`: el script 00 crea el rol sin clave y el paso 4 falla con `fe_sendauth: no password supplied`.
3. Explicar el ajuste de `$releasever_minor` del repo PGDG en CentOS Stream: no se vio en la fase 6 porque la instantánea ya tenía PostgreSQL, pero en la fase 2 `dnf` no encontraba `pgdg-common` sin él.
4. Opcional: `~/.pgpass` para no escribir la clave en cada script (nunca se sube, está en `.gitignore`).

## Seguridad: usuarios, roles y privilegios (Tarea 6)
Se ejecuta después de reconstruir la base, como superusuario y desde la carpeta `sistema-21`:
```bash
sudo -u postgres psql -d telesalud -v ON_ERROR_STOP=1 -a -f seguridad/10_roles_privilegios.sql
bash seguridad/aplicar_hba.sh                      # una línea de pg_hba.conf por cuenta
sudo -u postgres psql -c '\password s21_consulta'  # las claves las escribe el DBA, no van en Git
sudo -u postgres psql -c '\password s21_respaldo'
sudo -u postgres psql -c '\password s21_dba'
sudo -u postgres psql -d telesalud -f seguridad/11_pruebas.sql   # matriz de pruebas y objetos futuros
sudo -u postgres psql -d telesalud -f seguridad/12_revision.sql  # revisión final
```
| Rol (sin login) | Cuenta | Desde | Puede |
|---|---|---|---|
| rol_app | s21_app | 192.168.56.1/32 | leer, registrar y actualizar columnas puntuales; sin DELETE ni DDL |
| rol_consulta | s21_consulta | 192.168.56.1/32 | leer todo menos los datos personales del paciente y el motivo de la cita |
| rol_respaldo | s21_respaldo | 127.0.0.1/32 | `pg_read_all_data` (solo lectura, para pg_dump) |
| rol_admin → s21_owner | s21_dba | 127.0.0.1/32 | dueño de los objetos; no es superusuario ni crea roles |

### Parte D: sentencia de la IA en MariaDB 10.11
En la MV5 se instaló MariaDB 10.11 desde AppStream (`sudo dnf -y module install mariadb:10.11/server`). Las cuentas de prueba se crean bloqueadas y sin clave.
```bash
sudo mysql -vvv < seguridad/mariadb_prueba_ia.sql   # SET DEFAULT ROLE ALL TO ... -> ERROR 1064
sudo mysql -vvv < seguridad/mariadb_correcto.sql    # SET DEFAULT ROLE rol_ventas FOR ... -> Query OK
```
`seguridad/mysql8_correcto.sql` tiene la forma válida en MySQL 8.0/8.4 (no se ejecuta en la MV).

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
 seguridad/                   roles, privilegios, pg_hba por cuenta y prueba de MariaDB (Tarea 6)
 docs/ficha.md  docs/runbook.md
```
