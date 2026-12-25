-- 02: datos sinteticos (inventados) con GENERATE_SERIES, sin datos reales
-- todo es deterministico: si se ejecuta en una base limpia salen siempre los mismos conteos
SET NOCOUNT ON
GO

INSERT INTO dbo.Convenio (Nombre, Descuento) VALUES
(N'Particular', 0), (N'Seguro Andino (ficticio)', 30), (N'Plan Corporativo Ríos', 20), (N'Convenio Universitario', 15);

INSERT INTO dbo.Medico (Nombre, Especialidad, Tarifa) VALUES
(N'Dra. Valeria Mendoza', N'Medicina general', 25), (N'Dr. Andrés Cedeño', N'Cardiología', 45),
(N'Dra. Lucía Vera', N'Pediatría', 30), (N'Dr. Mateo Zambrano', N'Dermatología', 35),
(N'Dra. Camila Torres', N'Psiquiatría', 40), (N'Dr. Javier Alvarado', N'Endocrinología', 40);
GO

-- 1000 pacientes
INSERT INTO dbo.Paciente (Nombres, Apellidos, Nacimiento, Sexo, Telefono, Email, Ciudad, ConvenioID)
SELECT CHOOSE(1 + g.value % 8, N'Ana', N'Luis', N'María', N'Carlos', N'Sofía', N'Jorge', N'Valeria', N'Diego'),
       CHOOSE(1 + (g.value / 8) % 6, N'Mora', N'Vera', N'Zambrano', N'Cedeño', N'Torres', N'Alvarado') + N' ' + CAST(g.value AS nvarchar(10)),
       DATEADD(DAY, -(6000 + (g.value * 37) % 20000), '2026-01-01'),
       CASE WHEN g.value % 2 = 0 THEN 'F' ELSE 'M' END,
       '09' + RIGHT('00000000' + CAST(g.value AS varchar(8)), 8),
       N'paciente' + CAST(g.value AS nvarchar(10)) + N'@correo.test',
       CHOOSE(1 + g.value % 5, N'Quevedo', N'Babahoyo', N'Guayaquil', N'Valencia', N'Buena Fe'),
       1 + g.value % 4
FROM GENERATE_SERIES(1, 1000) AS g
ORDER BY g.value;
GO

-- 5000 citas: 16 turnos de 30 min por dia y por medico, sin choques de horario
INSERT INTO dbo.Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo, Estado, Sala)
SELECT 1 + (g.value * 7) % 1000,
       1 + g.value % 6,
       DATEADD(MINUTE, 30 * ((g.value / 6) % 16), DATEADD(DAY, g.value / 96, CAST('2026-01-05 08:00' AS datetime2(0)))),
       30,
       CASE WHEN g.value % 3 = 0 THEN N'Presencial' ELSE N'Videoconsulta' END,
       N'Consulta de control',
       CASE WHEN g.value % 10 = 0 THEN N'Cancelada'
            WHEN g.value % 10 IN (1, 2) THEN N'No asistió'
            WHEN g.value % 10 = 9 THEN N'Programada'
            ELSE N'Atendida' END,
       'sala-' + RIGHT('00000' + CAST(g.value AS varchar(5)), 5)
FROM GENERATE_SERIES(0, 4999) AS g
ORDER BY g.value;
GO

-- una factura por cada cita atendida (tarifa menos descuento del convenio, IVA 0 en salud)
INSERT INTO facturacion.Factura (CitaID, PacienteID, Fecha, Subtotal, Descuento, IVA, Total, Estado)
SELECT c.CitaID, c.PacienteID, c.FechaHora, m.Tarifa,
       ROUND(m.Tarifa * cv.Descuento / 100, 2), 0,
       m.Tarifa - ROUND(m.Tarifa * cv.Descuento / 100, 2),
       CASE WHEN c.CitaID % 3 = 0 THEN N'Pendiente' ELSE N'Pagada' END
FROM dbo.Cita c
JOIN dbo.Medico m ON m.MedicoID = c.MedicoID
JOIN dbo.Paciente p ON p.PacienteID = c.PacienteID
JOIN dbo.Convenio cv ON cv.ConvenioID = p.ConvenioID
WHERE c.Estado = N'Atendida'
ORDER BY c.CitaID;
GO

-- un pago por cada factura pagada
INSERT INTO facturacion.Pago (FacturaID, Fecha, Monto, Metodo)
SELECT f.FacturaID, DATEADD(HOUR, 1, f.Fecha), f.Total,
       CHOOSE(1 + f.FacturaID % 3, N'Efectivo', N'Transferencia', N'Tarjeta')
FROM facturacion.Factura f
WHERE f.Estado = N'Pagada'
ORDER BY f.FacturaID;
GO

-- bitacora de las citas a las que el paciente no asistio
INSERT INTO dbo.BitacoraInasistencia (CitaID, Paciente, FechaHora)
SELECT c.CitaID, p.Nombres + N' ' + p.Apellidos, c.FechaHora
FROM dbo.Cita c JOIN dbo.Paciente p ON p.PacienteID = c.PacienteID
WHERE c.Estado = N'No asistió'
ORDER BY c.CitaID;
GO
