-- 10_roles_privilegios.sql · Tarea 6 · S21 TeleSalud (PostgreSQL 16, MV5)
-- roles por funcion, cuentas y privilegios minimos
-- se ejecuta como superusuario:
--   sudo -u postgres psql -d telesalud -v ON_ERROR_STOP=1 -a -f seguridad/10_roles_privilegios.sql
-- ninguna contrasena va aqui: se ponen despues con \password

-- 1. dueno de los objetos (sin login). Antes todo era de s21_app, la cuenta de la aplicacion
SELECT 'CREATE ROLE s21_owner NOLOGIN'
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 's21_owner') \gexec
REASSIGN OWNED BY s21_app TO s21_owner;
ALTER DATABASE telesalud OWNER TO s21_owner;

-- 2. roles por funcion (sin login, solo agrupan privilegios)
SELECT format('CREATE ROLE %I NOLOGIN', r)
FROM unnest(ARRAY['rol_app', 'rol_consulta', 'rol_respaldo', 'rol_admin']) AS r
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) \gexec
COMMENT ON ROLE rol_app      IS 'Aplicacion web: agenda citas, registra pacientes y factura';
COMMENT ON ROLE rol_consulta IS 'Personal que solo consulta (auditor, jefatura)';
COMMENT ON ROLE rol_respaldo IS 'Proceso de respaldo (pg_dump)';
COMMENT ON ROLE rol_admin    IS 'Administracion de la base (DBA)';

-- 3. cuentas (LOGIN), una por funcion
SELECT format('CREATE ROLE %I LOGIN', u)
FROM unnest(ARRAY['s21_consulta', 's21_respaldo', 's21_dba']) AS u
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = u) \gexec
ALTER ROLE s21_app      LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE CONNECTION LIMIT 20;
ALTER ROLE s21_consulta LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE CONNECTION LIMIT 3 VALID UNTIL '2027-04-11';
ALTER ROLE s21_respaldo LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE CONNECTION LIMIT 2;
ALTER ROLE s21_dba      LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE CONNECTION LIMIT 2;
GRANT rol_app      TO s21_app;
GRANT rol_consulta TO s21_consulta;
GRANT rol_respaldo TO s21_respaldo;
GRANT rol_admin    TO s21_dba;
-- el DBA trabaja como dueno de los objetos
GRANT s21_owner    TO rol_admin;

-- 4. conexion a la base y uso de los esquemas
REVOKE ALL ON DATABASE telesalud FROM PUBLIC;
GRANT CONNECT ON DATABASE telesalud TO rol_app, rol_consulta, rol_respaldo, rol_admin;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public, facturacion TO rol_app, rol_consulta;

-- 5. aplicacion: lo que hace la web y nada mas (sin DELETE, sin DDL)
GRANT SELECT ON convenio, medico TO rol_app;
GRANT SELECT, INSERT ON paciente TO rol_app;
GRANT UPDATE (telefono, email, convenio_id, activo) ON paciente TO rol_app;
GRANT SELECT, INSERT ON cita TO rol_app;
GRANT UPDATE (fecha_hora, estado, sala) ON cita TO rol_app;
GRANT INSERT ON bitacora_inasistencia TO rol_app;
GRANT SELECT, INSERT ON facturacion.factura, facturacion.pago TO rol_app;
GRANT UPDATE (estado) ON facturacion.factura TO rol_app;

-- 6. consulta: lee todo menos los datos personales del paciente y el motivo de la cita (dato de salud)
GRANT SELECT ON convenio, medico TO rol_consulta;
REVOKE SELECT ON cita FROM rol_consulta;
GRANT SELECT (cita_id, paciente_id, medico_id, fecha_hora, duracion_min, modalidad, estado, sala, creada_en) ON cita TO rol_consulta;
GRANT SELECT ON facturacion.factura, facturacion.pago TO rol_consulta;
GRANT SELECT (paciente_id, hc, sexo, ciudad, convenio_id, activo, creado_en) ON paciente TO rol_consulta;
GRANT SELECT (bitacora_id, cita_id, fecha_hora, registrado) ON bitacora_inasistencia TO rol_consulta;

-- 7. respaldo: rol predefinido que lee todo (tambien lo que se cree despues), sin escribir
GRANT pg_read_all_data TO rol_respaldo;

-- 8. objetos futuros: lo que cree el dueno en estos esquemas se concede solo
ALTER DEFAULT PRIVILEGES FOR ROLE s21_owner IN SCHEMA public, facturacion
  GRANT SELECT ON TABLES TO rol_consulta;
ALTER DEFAULT PRIVILEGES FOR ROLE s21_owner IN SCHEMA public, facturacion
  GRANT SELECT, INSERT ON TABLES TO rol_app;
