# Ficha técnica · Sistema 21 · Expediente de telemedicina (TeleSalud S21)

**Propósito.** Llevar el expediente clínico de un centro de telemedicina: pacientes, médicos, convenios, citas presenciales y por videoconsulta, notas clínicas, prescripciones, consentimientos y la facturación de cada consulta.

**Usuarios típicos.** Médicos (registran notas y prescripciones), enfermería (agenda y signos), recepción/API web (agenda citas y registra pacientes), auditor (solo lectura) y el DBA.

## SGBD y justificación

| | SGBD principal | SGBD secundario |
|---|---|---|
| Motor | MongoDB 8.0 (replica set `rs0`) | SQL Server 2025 Developer |
| Modelo | Documental | Relacional |
| Arquitectura | Distribuida (replica set, hoy de un nodo, preparado para crecer) | Centralizada |
| Qué guarda | Notas clínicas, prescripciones, expedientes y consentimientos: documentos de forma variable | Pacientes, médicos, convenios, citas, facturas y pagos: datos con reglas fuertes e integridad referencial |

**CAP / PACELC (MongoDB).** Ante una partición de red MongoDB prioriza la **consistencia (CP)**: si el primario queda aislado deja de aceptar escrituras hasta que se elige otro primario. En PACELC se clasifica como **PC/EC** con `writeConcern: majority` y lecturas en el primario: sin partición también prefiere consistencia sobre latencia.

## Red de las MV

| MV | IP (NAT / solo-anfitrión) | SGBD | Puerto | Quién se conecta |
|---|---|---|---|---|
| MV1-WinServer2022-SQLServer | 10.0.2.3 / 192.168.56.101 | SQL Server 2025 | 1433 | Anfitrión (SSMS) y la app web de la MV5 |
| MV5-CentOS9-MongoDB | 10.0.2.4 / 192.168.56.102 | MongoDB 8.0.38 | 27017 (app web 8080) | Anfitrión (Compass) y la app web local |
