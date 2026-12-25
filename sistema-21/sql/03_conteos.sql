-- 03: conteo por tabla para comparar la base original con la reconstruida
SELECT 'convenio' AS tabla, count(*) AS filas FROM convenio
UNION ALL SELECT 'medico', count(*) FROM medico
UNION ALL SELECT 'paciente', count(*) FROM paciente
UNION ALL SELECT 'cita', count(*) FROM cita
UNION ALL SELECT 'bitacora_inasistencia', count(*) FROM bitacora_inasistencia
UNION ALL SELECT 'facturacion.factura', count(*) FROM facturacion.factura
UNION ALL SELECT 'facturacion.pago', count(*) FROM facturacion.pago;
