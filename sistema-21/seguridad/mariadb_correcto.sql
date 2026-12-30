-- mariadb_correcto.sql · Tarea 6, Parte D: version correcta para MariaDB 10.11
-- sudo mysql -vvv < seguridad/mariadb_correcto.sql
SET DEFAULT ROLE rol_ventas FOR 'app_ventas'@'10.0.2.15';
SELECT user, host, is_role, default_role FROM mysql.user
WHERE user IN ('app_ventas', 'rol_ventas');
SHOW CREATE USER 'app_ventas'@'10.0.2.15';
SHOW GRANTS FOR 'app_ventas'@'10.0.2.15';
SHOW GRANTS FOR rol_ventas;
