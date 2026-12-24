# ABD · Tarea 4 · Semana 5 — Sistema S21 · Expediente de telemedicina

Sentencias SQL, funciones y triggers del sistema **TeleSalud S21**.

- Motor relacional: **SQL Server 2025** (base `TeleSaludDB`, VM MV1 con Windows Server 2022)
- Parte D: **PostgreSQL** (VM Ubuntu-PG18)

## Scripts

| Archivo | Qué hace |
|---|---|
| `sqlserver/01_sentencias.sql` | 8 sentencias: JOIN, GROUP BY/HAVING, subconsulta, LEFT JOIN, INSERT, UPDATE y DELETE |
| `sqlserver/02_funciones.sql` | `fn_TotalConsulta` (escalar, determinista) y `fn_AgendaMedico` (de tabla) |
| `sqlserver/02b_pruebas_funciones.sql` | Casos que pasan y que fallan de las funciones |
| `sqlserver/03_triggers.sql` | Tabla `Auditoria_Cita`, `trg_Cita_Auditoria` y `trg_Cita_ValidarHorario` |
| `sqlserver/03b_pruebas_triggers.sql` | Casos que pasan y que fallan de los triggers |
| `sqlserver/04_medicion.sql` | 10 000 inserciones con y sin el trigger de auditoría (3 repeticiones) |
| `sqlserver/05_merge_sqlserver.sql` | Equivalente de `INSERT ... ON CONFLICT` con `MERGE` |
| `postgresql/07_parte_D_postgres.sql` | Reproducción del trigger de la IA y solución con `ON CONFLICT` |

Los datos son sintéticos.
