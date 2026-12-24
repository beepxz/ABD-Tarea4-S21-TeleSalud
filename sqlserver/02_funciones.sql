USE TeleSaludDB
GO
-- F1: funcion escalar, total que paga el paciente por una consulta
-- tarifa del medico menos el descuento de su convenio (IVA 0% en salud)
CREATE OR ALTER FUNCTION dbo.fn_TotalConsulta (@tarifa DECIMAL(9,2), @descuento DECIMAL(5,2))
RETURNS DECIMAL(9,2)
WITH SCHEMABINDING
AS
BEGIN
    -- si los datos no son validos devuelve NULL
    IF @tarifa <= 0 OR @descuento < 0 OR @descuento > 100
        RETURN NULL
    RETURN @tarifa - ROUND(@tarifa * @descuento / 100, 2)
END
GO

-- F2: funcion de tabla, agenda de un medico en un dia
CREATE OR ALTER FUNCTION dbo.fn_AgendaMedico (@medico INT, @dia DATE)
RETURNS TABLE
AS
RETURN (
    SELECT c.CitaID, CAST(c.FechaHora AS TIME(0)) AS hora, c.DuracionMin,
           p.HC, p.Nombres + ' ' + p.Apellidos AS paciente, c.Modalidad, c.Estado
    FROM dbo.Cita c
    JOIN dbo.Paciente p ON p.PacienteID = c.PacienteID
    WHERE c.MedicoID = @medico
      AND CAST(c.FechaHora AS DATE) = @dia
      AND c.Estado <> N'Cancelada'
)
GO

-- determinismo segun SQL Server
SELECT 'fn_TotalConsulta' AS funcion, OBJECTPROPERTY(OBJECT_ID('dbo.fn_TotalConsulta'), 'IsDeterministic') AS determinista
UNION ALL
SELECT 'fn_AgendaMedico', OBJECTPROPERTY(OBJECT_ID('dbo.fn_AgendaMedico'), 'IsDeterministic')
UNION ALL
SELECT 'fn_EdadPaciente (usa GETDATE)', OBJECTPROPERTY(OBJECT_ID('dbo.fn_EdadPaciente'), 'IsDeterministic')
