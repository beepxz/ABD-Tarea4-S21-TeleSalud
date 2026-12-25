-- 99: deja el servidor limpio antes de reconstruir (solo para pruebas de reproducibilidad)
-- OJO: borra la base TeleSaludDB_Repro, nunca la base de produccion TeleSaludDB
USE master
GO
IF DB_ID('TeleSaludDB_Repro') IS NOT NULL
BEGIN
    ALTER DATABASE TeleSaludDB_Repro SET SINGLE_USER WITH ROLLBACK IMMEDIATE
    DROP DATABASE TeleSaludDB_Repro
END
GO
