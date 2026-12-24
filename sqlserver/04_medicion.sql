USE TeleSaludDB
GO
-- tabla para guardar los tiempos
IF OBJECT_ID('Medicion_Trigger') IS NULL
    CREATE TABLE Medicion_Trigger (
        id INT IDENTITY(1,1) PRIMARY KEY,
        caso VARCHAR(20),
        repeticion INT,
        filas INT,
        ms INT
    )
GO
-- procedimiento que inserta 10 000 citas una por una y mide el tiempo
CREATE OR ALTER PROCEDURE sp_MedirInsercion @caso VARCHAR(20), @rep INT
AS
BEGIN
    SET NOCOUNT ON
    DECLARE @i INT = 1, @t0 DATETIME2(7) = SYSDATETIME()
    WHILE @i <= 10000
    BEGIN
        INSERT INTO Cita (PacienteID, MedicoID, FechaHora, DuracionMin, Modalidad, Motivo)
        VALUES (1, 1, DATEADD(MINUTE, @i * 30, '2031-01-01'), 30, N'Videoconsulta', N'carga')
        SET @i = @i + 1
    END
    INSERT INTO Medicion_Trigger (caso, repeticion, filas, ms)
    VALUES (@caso, @rep, 10000, DATEDIFF(MILLISECOND, @t0, SYSDATETIME()))

    -- limpiar sin auditar el borrado
    ALTER TABLE Cita DISABLE TRIGGER trg_Cita_Auditoria
    DELETE FROM Cita WHERE Motivo = N'carga'
    DELETE FROM Auditoria_Cita WHERE FechaDespues >= '2031-01-01'
END
GO
-- el trigger de horario se apaga en las dos pruebas para medir solo la auditoria
ALTER TABLE Cita DISABLE TRIGGER trg_Cita_ValidarHorario
GO
DECLARE @r INT = 1
WHILE @r <= 3
BEGIN
    ALTER TABLE Cita DISABLE TRIGGER trg_Cita_Auditoria
    EXEC sp_MedirInsercion 'SIN trigger', @r
    ALTER TABLE Cita ENABLE TRIGGER trg_Cita_Auditoria
    EXEC sp_MedirInsercion 'CON trigger', @r
    SET @r = @r + 1
END
ALTER TABLE Cita ENABLE TRIGGER trg_Cita_Auditoria
ALTER TABLE Cita ENABLE TRIGGER trg_Cita_ValidarHorario
GO
-- resultados
SELECT caso, repeticion, filas, ms FROM Medicion_Trigger ORDER BY caso, repeticion
SELECT caso, AVG(ms) AS promedio_ms, AVG(ms) / 10000.0 AS ms_por_fila FROM Medicion_Trigger GROUP BY caso
