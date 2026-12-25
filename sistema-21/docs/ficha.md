# Ficha técnica · Sistema 21 · Expediente de telemedicina (TeleSalud S21)

## 1. Sistema, propósito y usuarios típicos
Sistema 21, TeleSalud S21. Lleva el expediente clínico de un centro de telemedicina: pacientes, médicos, convenios, citas presenciales o por videoconsulta, notas clínicas, prescripciones, consentimientos y la factura de cada consulta.
Usuarios: médicos (notas y recetas), enfermería, recepción mediante la aplicación web (agenda y registro de pacientes), auditor (solo lectura) y DBA.

## 2. SGBD y justificación

| | SGBD principal | SGBD secundario |
|---|---|---|
| Motor | MongoDB 8.0 (replica set `rs0`) | SQL Server 2025 Developer |
| Modelo | Documental | Relacional |
| Arquitectura | Distribuida (replica set, hoy de un nodo) | Centralizada |
| Qué guarda | Notas clínicas, prescripciones, expedientes y consentimientos (forma variable) | Pacientes, médicos, convenios, citas, facturas y pagos (reglas fijas e integridad referencial) |

## 3. CAP y PACELC (MongoDB)
Ante una partición de red prioriza la consistencia (CP): si el primario queda aislado de la mayoría deja de aceptar escrituras hasta que se elige otro primario.
PACELC: PC/EC con `writeConcern: majority` y lecturas en el primario; sin partición también prefiere consistencia sobre latencia.

## 4. Red de las MV (Tabla 1)

| MV | IP (NAT / solo-anfitrión) | SGBD | Puerto | Quién se conecta |
|---|---|---|---|---|
| MV5-CentOS9-MongoDB | 10.0.2.4 / 192.168.56.102 | MongoDB 8.0.38 | 27017 (app web 8080) | Laptop (Compass) y app web local |
| MV1-WinServer2022-SQLServer | 10.0.2.3 / 192.168.56.101 | SQL Server 2025 | 1433 | Laptop (SSMS) y app web de la MV5 |
| Laptop (anfitrión) | 192.168.56.1 | Clientes Compass, mongosh, SSMS 22 | - | Administra las dos MV |
