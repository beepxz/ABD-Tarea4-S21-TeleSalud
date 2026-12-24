USE TeleSaludDB
GO
-- S1 (JOIN): citas programadas con el nombre del paciente y del medico
SELECT c.CitaID, p.HC, p.Nombres + ' ' + p.Apellidos AS paciente,
       m.Nombre AS medico, m.Especialidad, c.FechaHora, c.Modalidad
FROM Cita c
JOIN Paciente p ON p.PacienteID = c.PacienteID
JOIN Medico m ON m.MedicoID = c.MedicoID
WHERE c.Estado = N'Programada'
ORDER BY c.FechaHora

-- S2 (GROUP BY + HAVING): medicos con mas de 10 citas atendidas y lo que generaron
SELECT m.Nombre, m.Especialidad, COUNT(*) AS atendidas, SUM(f.Total) AS facturado
FROM Cita c
JOIN Medico m ON m.MedicoID = c.MedicoID
JOIN facturacion.Factura f ON f.CitaID = c.CitaID
WHERE c.Estado = N'Atendida'
GROUP BY m.Nombre, m.Especialidad
HAVING COUNT(*) > 10
ORDER BY facturado DESC

-- S3 (subconsulta): pacientes que tienen facturas pendientes por encima del promedio
SELECT p.HC, p.Nombres + ' ' + p.Apellidos AS paciente, f.Numero, f.Total
FROM facturacion.Factura f
JOIN Paciente p ON p.PacienteID = f.PacienteID
WHERE f.Estado = N'Pendiente'
  AND f.Total > (SELECT AVG(Total) FROM facturacion.Factura)

-- S4 (agregacion con LEFT JOIN): pacientes y facturado por convenio
SELECT cv.Nombre AS convenio, cv.Descuento,
       COUNT(DISTINCT p.PacienteID) AS pacientes,
       ISNULL(SUM(f.Total), 0) AS total_facturado
FROM Convenio cv
LEFT JOIN Paciente p ON p.ConvenioID = cv.ConvenioID
LEFT JOIN facturacion.Factura f ON f.PacienteID = p.PacienteID
GROUP BY cv.Nombre, cv.Descuento
ORDER BY total_facturado DESC

-- S5 (INSERT): paciente de prueba con datos inventados
INSERT INTO Paciente (Nombres, Apellidos, Nacimiento, Sexo, Telefono, Email, Ciudad, ConvenioID)
VALUES (N'Lucas', N'Prueba Tarea', '1998-07-15', 'M', '0990000000', N'lucas.prueba@correo.test', N'Quevedo', 3)

SELECT PacienteID, HC, Nombres, Apellidos, Ciudad, Telefono FROM Paciente WHERE Apellidos = N'Prueba Tarea'

-- S6 (UPDATE): el paciente cambia de ciudad y de telefono
UPDATE Paciente SET Ciudad = N'Valencia', Telefono = '0991111111'
WHERE Apellidos = N'Prueba Tarea'

SELECT PacienteID, HC, Nombres, Apellidos, Ciudad, Telefono FROM Paciente WHERE Apellidos = N'Prueba Tarea'

-- S7 (UPDATE con subconsulta): marcar como pagadas las facturas que ya se cubrieron con pagos
UPDATE facturacion.Factura SET Estado = N'Pagada'
WHERE Estado = N'Pendiente'
  AND Total <= (SELECT ISNULL(SUM(pg.Monto), 0) FROM facturacion.Pago pg WHERE pg.FacturaID = Factura.FacturaID)

-- S8 (DELETE): borrar el paciente de prueba
DELETE FROM Paciente WHERE Apellidos = N'Prueba Tarea'
SELECT COUNT(*) AS quedan FROM Paciente WHERE Apellidos = N'Prueba Tarea'
