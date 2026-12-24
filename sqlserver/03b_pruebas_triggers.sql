USE TeleSaludDB
GO
-- prueba T1 que pasa: se crea, se cambia y se borra una cita y todo queda auditado
INSERT INTO Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo)
VALUES (3, 6, '2027-02-01 09:00', 30, N'Videoconsulta', N'Prueba auditoria')

DECLARE @id INT = SCOPE_IDENTITY()
UPDATE Cita SET Estado = N'Cancelada' WHERE CitaID = @id
DELETE FROM Cita WHERE CitaID = @id

SELECT CitaID, Accion, EstadoAntes, EstadoDespues, FechaDespues, Usuario, FechaCambio
FROM Auditoria_Cita WHERE CitaID = @id ORDER BY AuditID
GO
-- prueba T1 que falla: modalidad no valida, el CHECK rechaza el insert
-- y como todo es una sola transaccion no queda nada en la auditoria
DECLARE @antes INT = (SELECT COUNT(*) FROM Auditoria_Cita)
BEGIN TRY
    INSERT INTO Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo)
    VALUES (3, 6, '2027-02-01 10:00', 30, N'Telefono', N'Prueba que falla')
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje
END CATCH
SELECT @antes AS auditoria_antes, COUNT(*) AS auditoria_despues FROM Auditoria_Cita
GO
-- prueba T2 que pasa: cita a las 11:00 con la Dra. Torres, no choca con nada
INSERT INTO Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo)
VALUES (4, 5, '2027-02-02 11:00', 30, N'Presencial', N'Prueba horario libre')

SELECT CitaID, MedicoID, FechaHora, DuracionMin, Estado, Motivo FROM Cita
WHERE MedicoID = 5 AND CAST(FechaHora AS DATE) = '2027-02-02'
GO
-- prueba T2 que falla: otra cita con la misma doctora a las 11:15 (se cruza)
DECLARE @antes INT = (SELECT COUNT(*) FROM Auditoria_Cita)
BEGIN TRY
    INSERT INTO Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo)
    VALUES (7, 5, '2027-02-02 11:15', 30, N'Presencial', N'Prueba choque de horario')
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje
END CATCH
-- la cita no se guardo y la auditoria tampoco cambio
SELECT CitaID, MedicoID, FechaHora, DuracionMin, Estado, Motivo FROM Cita
WHERE MedicoID = 5 AND CAST(FechaHora AS DATE) = '2027-02-02'
SELECT @antes AS auditoria_antes, COUNT(*) AS auditoria_despues FROM Auditoria_Cita
