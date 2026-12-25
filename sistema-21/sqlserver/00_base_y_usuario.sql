-- 00: crea la base y conecta el usuario de la aplicacion (minimo privilegio)
-- se ejecuta con un login administrador (s21_admin) conectado a master
-- el login s21_api ya existe en el servidor; su contrasena NO va en el repositorio
IF DB_ID('TeleSaludDB_Repro') IS NULL
    CREATE DATABASE TeleSaludDB_Repro
GO
USE TeleSaludDB_Repro
GO
IF SCHEMA_ID('facturacion') IS NULL
    EXEC ('CREATE SCHEMA facturacion')
GO
IF USER_ID('s21_api') IS NULL
    CREATE USER s21_api FOR LOGIN s21_api
IF DATABASE_PRINCIPAL_ID('rol_api') IS NULL
    CREATE ROLE rol_api
ALTER ROLE rol_api ADD MEMBER s21_api
GO
