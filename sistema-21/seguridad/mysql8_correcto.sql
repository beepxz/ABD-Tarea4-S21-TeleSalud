-- mysql8_correcto.sql · Tarea 6, Parte D: version correcta para MySQL 8.0 / 8.4
-- (en MySQL 8 la forma de la IA si es valida)
CREATE ROLE 'rol_ventas';
GRANT SELECT, INSERT ON ventas_demo.* TO 'rol_ventas';
CREATE USER 'app_ventas'@'10.0.2.15' ACCOUNT LOCK;
GRANT 'rol_ventas' TO 'app_ventas'@'10.0.2.15';
SET DEFAULT ROLE ALL TO 'app_ventas'@'10.0.2.15';
-- o, igual de valido: ALTER USER 'app_ventas'@'10.0.2.15' DEFAULT ROLE 'rol_ventas';
