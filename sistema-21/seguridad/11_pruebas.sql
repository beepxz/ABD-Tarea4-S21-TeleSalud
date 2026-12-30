-- 11_pruebas.sql · Tarea 6 · pruebas de la matriz de acceso
--   sudo -u postgres psql -d telesalud -f seguridad/11_pruebas.sql
\pset pager off

-- funcion de prueba: corre la sentencia como otro rol y deshace lo que hizo
CREATE OR REPLACE FUNCTION public.probar_como(rol text, sentencia text)
RETURNS text LANGUAGE plpgsql AS $$
DECLARE r text;
BEGIN
  BEGIN
    EXECUTE format('SET LOCAL ROLE %I', rol);
    EXECUTE sentencia;
    r := 'OK';
    RAISE EXCEPTION USING ERRCODE = 'P0099';
  EXCEPTION
    WHEN SQLSTATE 'P0099' THEN NULL;
    WHEN OTHERS THEN r := 'ERROR (' || SQLSTATE || '): ' || SQLERRM;
  END;
  RETURN r;
END $$;
REVOKE ALL ON FUNCTION public.probar_como(text, text) FROM PUBLIC;

-- E2, E3, E4: una prueba permitida y una rechazada por cuenta
SELECT u AS cuenta, p AS prueba, public.probar_como(u, s) AS resultado
FROM (VALUES
  ('s21_app',      '1 agendar una cita',            'INSERT INTO cita (paciente_id, medico_id, fecha_hora, modalidad, motivo) VALUES (1, 1, ''2027-01-04 08:00'', ''Presencial'', ''Control'')'),
  ('s21_app',      '2 borrar un paciente',          'DELETE FROM paciente WHERE paciente_id = 1'),
  ('s21_app',      '3 crear una tabla',             'CREATE TABLE public.copia AS SELECT * FROM paciente'),
  ('s21_consulta', '1 leer facturas',               'SELECT count(*) FROM facturacion.factura'),
  ('s21_consulta', '2 leer telefono del paciente',  'SELECT telefono FROM paciente'),
  ('s21_consulta', '3 cambiar una cita',            'UPDATE cita SET estado = ''Cancelada'' WHERE cita_id = 1'),
  ('s21_consulta', '4 leer motivo de la cita',      'SELECT motivo FROM cita'),
  ('s21_respaldo', '1 leer pacientes (respaldo)',   'SELECT count(*) FROM paciente'),
  ('s21_respaldo', '2 borrar pagos',                'DELETE FROM facturacion.pago'),
  ('s21_dba',      '1 crear un indice',             'CREATE INDEX ix_prueba ON paciente (ciudad)'),
  ('s21_dba',      '2 crear otro rol',              'CREATE ROLE intruso LOGIN')
) AS t(u, p, s)
ORDER BY 1, 2;

-- E1: privilegios por defecto con una tabla nueva
SET ROLE s21_owner;
DROP TABLE IF EXISTS public.receta_nueva;
CREATE TABLE public.receta_nueva (id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY, cita_id int REFERENCES cita, detalle text NOT NULL);
RESET ROLE;
SELECT u AS cuenta, p AS prueba, public.probar_como(u, s) AS resultado
FROM (VALUES
  ('s21_consulta', '1 leer la tabla nueva',      'SELECT count(*) FROM public.receta_nueva'),
  ('s21_app',      '2 insertar en la tabla nueva','INSERT INTO public.receta_nueva (cita_id, detalle) VALUES (1, ''Paracetamol 500 mg'')'),
  ('s21_app',      '3 borrar de la tabla nueva',  'DELETE FROM public.receta_nueva'),
  ('s21_consulta', '4 insertar en la tabla nueva','INSERT INTO public.receta_nueva (cita_id, detalle) VALUES (1, ''x'')')
) AS t(u, p, s)
ORDER BY 1, 2;
SELECT grantee, privilege_type FROM information_schema.role_table_grants
WHERE table_name = 'receta_nueva' AND grantee LIKE 'rol_%' ORDER BY 1, 2;
DROP TABLE public.receta_nueva;
