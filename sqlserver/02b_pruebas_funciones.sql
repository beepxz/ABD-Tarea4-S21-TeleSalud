USE TeleSaludDB
GO
-- prueba F1 que pasa: tarifa 45 con 30% de descuento = 31.50
SELECT dbo.fn_TotalConsulta(45, 30) AS caso_ok,
       dbo.fn_TotalConsulta(25, 0) AS particular

-- la uso junto a los datos reales
SELECT TOP 5 p.HC, cv.Nombre AS convenio, m.Nombre AS medico, m.Tarifa,
       dbo.fn_TotalConsulta(m.Tarifa, cv.Descuento) AS paga
FROM Cita c
JOIN Paciente p ON p.PacienteID = c.PacienteID
JOIN Convenio cv ON cv.ConvenioID = p.ConvenioID
JOIN Medico m ON m.MedicoID = c.MedicoID
WHERE cv.Descuento > 0

-- prueba F1 que falla: descuento de 150% no es valido, devuelve NULL
SELECT dbo.fn_TotalConsulta(45, 150) AS descuento_invalido,
       dbo.fn_TotalConsulta(-10, 20) AS tarifa_negativa
GO
-- prueba F2 que pasa: agenda del Dr. Cedeno (id 2) el 4 de enero de 2027
SELECT * FROM dbo.fn_AgendaMedico(2, '2027-01-04')
GO
-- prueba F2 que falla: fecha que no existe
SELECT * FROM dbo.fn_AgendaMedico(2, '2027-02-30')
