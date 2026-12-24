USE TeleSaludDB
GO
-- tabla donde se guarda la auditoria de las citas
CREATE TABLE Auditoria_Cita (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    CitaID INT NOT NULL,
    Accion VARCHAR(10) NOT NULL,
    EstadoAntes NVARCHAR(20) NULL,
    EstadoDespues NVARCHAR(20) NULL,
    FechaAntes DATETIME2(0) NULL,
    FechaDespues DATETIME2(0) NULL,
    Usuario NVARCHAR(128) NOT NULL DEFAULT SUSER_SNAME(),
    FechaCambio DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
)
GO

-- T1: trigger de auditoria (AFTER INSERT, UPDATE, DELETE, por sentencia)
CREATE OR ALTER TRIGGER trg_Cita_Auditoria
ON Cita
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON
    INSERT INTO Auditoria_Cita (CitaID, Accion, EstadoAntes, EstadoDespues, FechaAntes, FechaDespues)
    SELECT ISNULL(i.CitaID, d.CitaID),
           CASE WHEN i.CitaID IS NULL THEN 'DELETE'
                WHEN d.CitaID IS NULL THEN 'INSERT'
                ELSE 'UPDATE' END,
           d.Estado, i.Estado, d.FechaHora, i.FechaHora
    FROM inserted i
    FULL JOIN deleted d ON d.CitaID = i.CitaID
END
GO

-- T2: trigger de integridad, un medico no puede tener dos citas que se crucen
-- (eso no se puede hacer con PK, FK ni CHECK porque hay que comparar filas)
CREATE OR ALTER TRIGGER trg_Cita_ValidarHorario
ON Cita
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON
    IF NOT (UPDATE(FechaHora) OR UPDATE(DuracionMin) OR UPDATE(MedicoID) OR UPDATE(Estado))
        RETURN

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Cita c ON c.MedicoID = i.MedicoID AND c.CitaID <> i.CitaID
        WHERE i.Estado IN (N'Programada', N'Atendida')
          AND c.Estado IN (N'Programada', N'Atendida')
          AND c.FechaHora < DATEADD(MINUTE, i.DuracionMin, i.FechaHora)
          AND i.FechaHora < DATEADD(MINUTE, c.DuracionMin, c.FechaHora)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50010, N'El medico ya tiene otra cita en ese horario.', 1;
    END
END
GO

-- ver los triggers que tiene la tabla Cita
SELECT name, is_disabled, is_instead_of_trigger FROM sys.triggers WHERE parent_id = OBJECT_ID('Cita')
