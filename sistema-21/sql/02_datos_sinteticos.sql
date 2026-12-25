-- 02: datos sinteticos (inventados) con generate_series, sin datos reales
-- todo es deterministico: en una base limpia salen siempre los mismos conteos
-- uso: psql -h localhost -U s21_app -d telesalud -v ON_ERROR_STOP=1 -f sql/02_datos_sinteticos.sql

INSERT INTO convenio (nombre, descuento) VALUES
('Particular', 0), ('Seguro Andino (ficticio)', 30), ('Plan Corporativo Ríos', 20), ('Convenio Universitario', 15);

INSERT INTO medico (nombre, especialidad, tarifa) VALUES
('Dra. Valeria Mendoza', 'Medicina general', 25), ('Dr. Andrés Cedeño', 'Cardiología', 45),
('Dra. Lucía Vera', 'Pediatría', 30), ('Dr. Mateo Zambrano', 'Dermatología', 35),
('Dra. Camila Torres', 'Psiquiatría', 40), ('Dr. Javier Alvarado', 'Endocrinología', 40);

-- 1000 pacientes
INSERT INTO paciente (nombres, apellidos, nacimiento, sexo, telefono, email, ciudad, convenio_id)
SELECT (ARRAY['Ana','Luis','María','Carlos','Sofía','Jorge','Valeria','Diego'])[1 + g % 8],
       (ARRAY['Mora','Vera','Zambrano','Cedeño','Torres','Alvarado'])[1 + (g / 8) % 6] || ' ' || g,
       date '2026-01-01' - (6000 + (g * 37) % 20000),
       CASE WHEN g % 2 = 0 THEN 'F' ELSE 'M' END,
       '09' || lpad(g::text, 8, '0'),
       'paciente' || g || '@correo.test',
       (ARRAY['Quevedo','Babahoyo','Guayaquil','Valencia','Buena Fe'])[1 + g % 5],
       1 + g % 4
FROM generate_series(1, 1000) AS g
ORDER BY g;

-- 5000 citas: 16 turnos de 30 min por dia y por medico, sin choques de horario
INSERT INTO cita (paciente_id, medico_id, fecha_hora, duracion_min, modalidad, motivo, estado, sala)
SELECT 1 + (g * 7) % 1000,
       1 + g % 6,
       timestamp '2026-01-05 08:00' + (g / 96) * interval '1 day' + ((g / 6) % 16) * interval '30 minutes',
       30,
       CASE WHEN g % 3 = 0 THEN 'Presencial' ELSE 'Videoconsulta' END,
       'Consulta de control',
       CASE WHEN g % 10 = 0 THEN 'Cancelada'
            WHEN g % 10 IN (1, 2) THEN 'No asistió'
            WHEN g % 10 = 9 THEN 'Programada'
            ELSE 'Atendida' END,
       'sala-' || lpad(g::text, 5, '0')
FROM generate_series(0, 4999) AS g
ORDER BY g;

-- una factura por cada cita atendida (tarifa menos descuento del convenio, IVA 0 en salud)
INSERT INTO facturacion.factura (cita_id, paciente_id, fecha, subtotal, descuento, iva, total, estado)
SELECT c.cita_id, c.paciente_id, c.fecha_hora, m.tarifa,
       round(m.tarifa * cv.descuento / 100, 2), 0,
       m.tarifa - round(m.tarifa * cv.descuento / 100, 2),
       CASE WHEN c.cita_id % 3 = 0 THEN 'Pendiente' ELSE 'Pagada' END
FROM cita c
JOIN medico m ON m.medico_id = c.medico_id
JOIN paciente p ON p.paciente_id = c.paciente_id
JOIN convenio cv ON cv.convenio_id = p.convenio_id
WHERE c.estado = 'Atendida'
ORDER BY c.cita_id;

-- un pago por cada factura pagada
INSERT INTO facturacion.pago (factura_id, fecha, monto, metodo)
SELECT f.factura_id, f.fecha + interval '1 hour', f.total,
       (ARRAY['Efectivo','Transferencia','Tarjeta'])[1 + f.factura_id % 3]
FROM facturacion.factura f
WHERE f.estado = 'Pagada'
ORDER BY f.factura_id;

-- bitacora de las citas a las que el paciente no asistio
INSERT INTO bitacora_inasistencia (cita_id, paciente, fecha_hora)
SELECT c.cita_id, p.nombres || ' ' || p.apellidos, c.fecha_hora
FROM cita c JOIN paciente p ON p.paciente_id = c.paciente_id
WHERE c.estado = 'No asistió'
ORDER BY c.cita_id;
