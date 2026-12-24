-- equivalente en SQL Server: MERGE (no existe ON CONFLICT)
USE tempdb
GO
DROP TABLE IF EXISTS ventas
CREATE TABLE ventas (id INT PRIMARY KEY, monto DECIMAL(10,2))
INSERT INTO ventas VALUES (1, 100), (2, 200)
GO
-- clave que ya existe (1) y clave nueva (3)
MERGE ventas WITH (HOLDLOCK) AS t
USING (VALUES (1, 150.00), (3, 300.00)) AS s (id, monto)
ON t.id = s.id
WHEN MATCHED THEN UPDATE SET t.monto = s.monto
WHEN NOT MATCHED THEN INSERT (id, monto) VALUES (s.id, s.monto)
OUTPUT $action AS accion, inserted.id, inserted.monto;

SELECT COUNT(*) AS filas FROM ventas
SELECT * FROM ventas ORDER BY id
DROP TABLE ventas
