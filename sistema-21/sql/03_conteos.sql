-- 03: conteo por tabla para comparar la base original con la reconstruida
SELECT 'Convenio' AS tabla, COUNT(*) AS filas FROM dbo.Convenio
UNION ALL SELECT 'Medico', COUNT(*) FROM dbo.Medico
UNION ALL SELECT 'Paciente', COUNT(*) FROM dbo.Paciente
UNION ALL SELECT 'Cita', COUNT(*) FROM dbo.Cita
UNION ALL SELECT 'BitacoraInasistencia', COUNT(*) FROM dbo.BitacoraInasistencia
UNION ALL SELECT 'facturacion.Factura', COUNT(*) FROM facturacion.Factura
UNION ALL SELECT 'facturacion.Pago', COUNT(*) FROM facturacion.Pago;
