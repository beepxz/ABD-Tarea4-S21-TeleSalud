# sistema-21 · TeleSalud S21 (Expediente de telemedicina)

Cómo reconstruir la base relacional del sistema desde cero usando solo este repositorio.

## Requisitos
- MV1 con SQL Server 2025 encendida y accesible en `192.168.56.101:1433`.
- SSMS 22 en el anfitrión, conectado con el login administrador `s21_admin` (nunca `sa`, que está deshabilitado).
- El login de la aplicación `s21_api` ya creado en el servidor (su contraseña se entrega aparte, no está en Git).
- Este repositorio copiado en `C:\Users\User\Downloads\sistema-21` (o cambiar la variable `RUTA`).

## Pasos
0. **Partir de una base limpia** (agregado después de la prueba de la fase 6: los scripts no son idempotentes y, si la base ya existe, `01_esquema.sql` falla con «Ya hay un objeto con el nombre Convenio»).
1. En SSMS abrir una consulta nueva y activar **Consulta → Modo SQLCMD**.
2. Ejecutar:
   ```sql
   :on error exit
   :setvar RUTA "C:\Users\User\Downloads\sistema-21\sql"
   :r $(RUTA)\99_borrar_base.sql
   :r $(RUTA)\00_base_y_usuario.sql
   :r $(RUTA)\01_esquema.sql
   :r $(RUTA)\02_datos_sinteticos.sql
   :r $(RUTA)\03_conteos.sql
   ```
3. Verificar los conteos esperados:

| Tabla | Filas |
|---|---|
| Convenio | 4 |
| Medico | 6 |
| Paciente | 1000 |
| Cita | 5000 |
| BitacoraInasistencia | 1000 |
| facturacion.Factura | 3000 |
| facturacion.Pago | 2000 |

## Estructura
```
sistema-21/
 README.md
 .gitignore
 sql/00_base_y_usuario.sql      base TeleSaludDB_Repro, esquema facturacion, usuario s21_api y rol_api
 sql/01_esquema.sql             7 tablas con PK, FK, UNIQUE, CHECK e índices
 sql/02_datos_sinteticos.sql    datos inventados con GENERATE_SERIES
 sql/03_conteos.sql             conteo por tabla
 sql/99_borrar_base.sql         limpia la base de pruebas antes de reconstruir
 config/mongod.fragmento.conf   escucha, TLS y autorización de MongoDB (sin secretos)
 config/firewalld-reglas.txt    reglas del firewall de la MV5
 config/sqlserver-acceso.txt    escucha, logins y roles de SQL Server
 docs/ficha.md                  ficha técnica del sistema
 docs/runbook.md                iniciar, detener y diagnosticar los servicios
```

## Correcciones al README tras la prueba de reproducibilidad
1. Faltaba el paso 0 (base limpia). Se agregó `sql/99_borrar_base.sql`.
2. Faltaba indicar que la consulta debe estar en **Modo SQLCMD**; sin eso `:r` y `:on error exit` dan error de sintaxis.
3. Faltaba aclarar que el login `s21_api` debe existir antes de `00_base_y_usuario.sql`.
