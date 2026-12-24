-- Parte D: reproducir el trigger que dio la IA (PostgreSQL)
DROP TABLE IF EXISTS ventas;
CREATE TABLE ventas (
    id INT PRIMARY KEY,
    monto NUMERIC(10,2)
);
INSERT INTO ventas VALUES (1, 100), (2, 200);

-- trigger tal cual lo dio la IA
CREATE OR REPLACE FUNCTION ventas_ins_a_upd() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE ventas SET monto = NEW.monto WHERE id = NEW.id;
    RETURN NULL; -- cancela el INSERT original
END $$;

CREATE TRIGGER trg_ventas_ins BEFORE INSERT ON ventas
FOR EACH ROW EXECUTE FUNCTION ventas_ins_a_upd();

SELECT COUNT(*) AS filas_antes FROM ventas;

-- caso 1: clave que ya existe (deberia actualizar)
INSERT INTO ventas VALUES (1, 150);
SELECT * FROM ventas ORDER BY id;

-- caso 2: clave nueva (deberia insertarse... pero se pierde)
INSERT INTO ventas VALUES (3, 300);
SELECT COUNT(*) AS filas_despues FROM ventas;
SELECT * FROM ventas WHERE id = 3;

-- solucion: quitar el trigger y usar INSERT ... ON CONFLICT
DROP TRIGGER trg_ventas_ins ON ventas;
DROP FUNCTION ventas_ins_a_upd();

INSERT INTO ventas VALUES (3, 300)
ON CONFLICT (id) DO UPDATE SET monto = EXCLUDED.monto;

INSERT INTO ventas VALUES (1, 175)
ON CONFLICT (id) DO UPDATE SET monto = EXCLUDED.monto;

SELECT COUNT(*) AS filas_final FROM ventas;
SELECT * FROM ventas ORDER BY id;
