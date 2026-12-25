# Ficha técnica · Sistema 21 · Expediente de telemedicina (TeleSalud S21)

## 1. Sistema, propósito y usuarios típicos
Sistema 21, TeleSalud S21. Lleva el expediente clínico de un centro de telemedicina: pacientes, médicos, convenios, citas presenciales o por videoconsulta, la bitácora de inasistencias y la factura y el pago de cada consulta; además guarda notas clínicas, prescripciones y consentimientos.
Usuarios: médicos, enfermería, recepción mediante la aplicación web, un auditor de solo lectura y el DBA.

## 2. SGBD y justificación

| | SGBD principal | SGBD secundario |
|---|---|---|
| Motor | PostgreSQL 16 (MV5, CentOS Stream 9) | SQL Server 2025 Developer (MV1, Windows Server 2022) |
| Modelo | Relacional | Relacional |
| Arquitectura | Centralizada | Centralizada |
| Qué guarda | Base `telesalud`: citas, pacientes, médicos, convenios, facturas y pagos (7 tablas con PK, FK y CHECK) | Base `TeleSaludDB` del proyecto de la materia, con la misma estructura |

Componente distribuido del sistema: MongoDB 8.0 en la MV5 como replica set `rs0`, para los documentos clínicos (notas, prescripciones, consentimientos), cuya forma cambia de un documento a otro.

## 3. CAP y PACELC (MongoDB, replica set)
Ante una partición prioriza la consistencia (CP): si el primario queda aislado de la mayoría deja de aceptar escrituras hasta que se elige otro primario.
PACELC: PC/EC con `writeConcern: majority` y lecturas en el primario.

## 4. Red de las MV (Tabla 1)

| MV | IP (NAT / solo-anfitrión) | SGBD | Puerto | Quién se conecta |
|---|---|---|---|---|
| MV5-CentOS9-MongoDB | 10.0.2.4 / 192.168.56.102 | PostgreSQL 16.16 y MongoDB 8.0.38 | 5432 y 27017 | Solo el anfitrión 192.168.56.1 (DBeaver con s21_app; Compass) |
| MV1-WinServer2022-SQLServer | 10.0.2.3 / 192.168.56.101 | SQL Server 2025 | 1433 | El anfitrión (SSMS) |
| Laptop (anfitrión) | 192.168.56.1 | Clientes: DBeaver, SSMS 22, Compass | - | Administra las dos MV |
