-- mariadb_prueba_ia.sql · Tarea 6, Parte D
-- sentencias que la IA dijo que funcionan en MariaDB 10.11
-- se ejecuta en la MV5 con: sudo mysql -vvv < seguridad/mariadb_prueba_ia.sql
-- la cuenta se crea bloqueada y sin contrasena (no hay secretos en el script)
SELECT VERSION();
CREATE DATABASE IF NOT EXISTS ventas_demo;
CREATE TABLE IF NOT EXISTS ventas_demo.venta (id INT AUTO_INCREMENT PRIMARY KEY, total DECIMAL(10,2) NOT NULL);
DROP USER IF EXISTS 'app_ventas'@'10.0.2.15';
DROP ROLE IF EXISTS rol_ventas;
CREATE ROLE rol_ventas;
GRANT SELECT, INSERT ON ventas_demo.* TO rol_ventas;
CREATE USER 'app_ventas'@'10.0.2.15' ACCOUNT LOCK;
GRANT rol_ventas TO 'app_ventas'@'10.0.2.15';
-- la sentencia que la IA dio por valida:
SET DEFAULT ROLE ALL TO 'app_ventas'@'10.0.2.15';
