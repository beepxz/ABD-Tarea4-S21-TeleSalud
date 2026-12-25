-- 00: usuario propio del sistema y su base (se ejecuta como postgres)
-- uso: sudo -u postgres psql -v ON_ERROR_STOP=1 -f sql/00_rol_y_base.sql
-- la contrasena NO va aqui: despues se pone con \password s21_app
CREATE ROLE s21_app LOGIN;
CREATE DATABASE telesalud OWNER s21_app;
-- nadie mas que el dueno puede conectarse a la base
REVOKE CONNECT ON DATABASE telesalud FROM PUBLIC;
