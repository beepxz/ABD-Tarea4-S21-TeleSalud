-- 12_revision.sql · E5: revision final de cuentas y privilegios
\pset pager off
-- cuentas, a que rol pertenecen y sus atributos
SELECT r.rolname AS cuenta, string_agg(g.rolname, ', ') AS miembro_de,
       r.rolsuper AS superusuario, r.rolcreaterole AS crea_roles, r.rolcreatedb AS crea_bases,
       r.rolconnlimit AS limite, r.rolvaliduntil AS vence
FROM pg_roles r
LEFT JOIN pg_auth_members m ON m.member = r.oid
LEFT JOIN pg_roles g ON g.oid = m.roleid
WHERE r.rolname IN ('s21_app', 's21_consulta', 's21_respaldo', 's21_dba')
GROUP BY 1, 3, 4, 5, 6, 7 ORDER BY 1;
-- privilegios por tabla de cada rol
SELECT grantee AS rol, table_schema || '.' || table_name AS tabla,
       string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privilegios
FROM information_schema.role_table_grants
WHERE grantee LIKE 'rol_%'
GROUP BY 1, 2 ORDER BY 1, 2;
-- privilegios solo por columna
SELECT grantee AS rol, table_name AS tabla, privilege_type AS priv,
       string_agg(column_name, ', ' ORDER BY column_name) AS columnas
FROM information_schema.column_privileges c
WHERE grantee LIKE 'rol_%'
  AND NOT EXISTS (SELECT 1 FROM information_schema.role_table_grants t
                  WHERE t.grantee = c.grantee AND t.table_name = c.table_name AND t.privilege_type = c.privilege_type)
GROUP BY 1, 2, 3 ORDER BY 1, 2, 3;
-- privilegios por defecto
SELECT pg_get_userbyid(defaclrole) AS dueno, defaclnamespace::regnamespace AS esquema,
       defaclacl AS concede
FROM pg_default_acl ORDER BY 2;
-- reglas de acceso por host
SELECT line_number AS linea, type, database, user_name, address, auth_method
FROM pg_hba_file_rules ORDER BY 1;
