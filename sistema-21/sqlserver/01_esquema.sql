-- 01: esquema del sistema S21 TeleSalud (SQL Server 2025)
-- 7 tablas relacionadas: Convenio, Medico, Paciente, Cita, BitacoraInasistencia,
-- facturacion.Factura y facturacion.Pago
-- ejecutar sobre la base creada en 00_base_y_usuario.sql
SET NOCOUNT ON
GO

CREATE TABLE dbo.Convenio (
    ConvenioID int IDENTITY(1,1) NOT NULL,
    Nombre nvarchar(80) NOT NULL,
    Descuento decimal(5,2) NOT NULL,
    CONSTRAINT PK_Convenio PRIMARY KEY (ConvenioID),
    CONSTRAINT UQ_Convenio_Nombre UNIQUE (Nombre),
    CONSTRAINT CK_Convenio_Desc CHECK (Descuento >= 0 AND Descuento <= 100)
);
GO

CREATE TABLE dbo.Medico (
    MedicoID int IDENTITY(1,1) NOT NULL,
    Nombre nvarchar(120) NOT NULL,
    Especialidad nvarchar(60) NOT NULL,
    Tarifa decimal(10,2) NOT NULL,
    Activo bit NOT NULL CONSTRAINT DF_Medico_Activo DEFAULT (1),
    CONSTRAINT PK_Medico PRIMARY KEY (MedicoID),
    CONSTRAINT CK_Medico_Tarifa CHECK (Tarifa > 0)
);
GO

CREATE TABLE dbo.Paciente (
    PacienteID int IDENTITY(1,1) NOT NULL,
    HC AS (N'HC-' + RIGHT(N'000000' + CONVERT(nvarchar(10), 1000 + PacienteID), 6)) PERSISTED,
    Nombres nvarchar(80) NOT NULL,
    Apellidos nvarchar(80) NOT NULL,
    Nacimiento date NOT NULL,
    Sexo char(1) NOT NULL,
    Telefono varchar(15) NULL,
    Email nvarchar(120) NULL,
    Ciudad nvarchar(60) NOT NULL,
    ConvenioID int NOT NULL,
    Activo bit NOT NULL CONSTRAINT DF_Paciente_Activo DEFAULT (1),
    CreadoEn datetime2(0) NOT NULL CONSTRAINT DF_Paciente_Creado DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Paciente PRIMARY KEY (PacienteID),
    CONSTRAINT CK_Paciente_Sexo CHECK (Sexo IN ('M', 'F')),
    CONSTRAINT FK_Paciente_Convenio FOREIGN KEY (ConvenioID) REFERENCES dbo.Convenio (ConvenioID)
);
GO

CREATE TABLE dbo.Cita (
    CitaID int IDENTITY(1,1) NOT NULL,
    PacienteID int NOT NULL,
    MedicoID int NOT NULL,
    FechaHora datetime2(0) NOT NULL,
    DuracionMin smallint NOT NULL CONSTRAINT DF_Cita_Dur DEFAULT (30),
    Modalidad nvarchar(20) NOT NULL,
    Motivo nvarchar(200) NOT NULL,
    Estado nvarchar(20) NOT NULL CONSTRAINT DF_Cita_Estado DEFAULT (N'Programada'),
    Sala varchar(30) NULL,
    CreadaEn datetime2(0) NOT NULL CONSTRAINT DF_Cita_Creada DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Cita PRIMARY KEY (CitaID),
    CONSTRAINT CK_Cita_Dur CHECK (DuracionMin BETWEEN 10 AND 120),
    CONSTRAINT CK_Cita_Estado CHECK (Estado IN (N'Programada', N'Atendida', N'No asistió', N'Cancelada')),
    CONSTRAINT CK_Cita_Mod CHECK (Modalidad IN (N'Presencial', N'Videoconsulta')),
    CONSTRAINT FK_Cita_Paciente FOREIGN KEY (PacienteID) REFERENCES dbo.Paciente (PacienteID),
    CONSTRAINT FK_Cita_Medico FOREIGN KEY (MedicoID) REFERENCES dbo.Medico (MedicoID)
);
GO
CREATE INDEX IX_Cita_Medico_Fecha ON dbo.Cita (MedicoID, FechaHora);
CREATE INDEX IX_Cita_Paciente_Fecha ON dbo.Cita (PacienteID, FechaHora);
CREATE INDEX IX_Cita_Estado_Fecha ON dbo.Cita (Estado, FechaHora);
GO

CREATE TABLE dbo.BitacoraInasistencia (
    BitacoraID int IDENTITY(1,1) NOT NULL,
    CitaID int NOT NULL,
    Paciente nvarchar(170) NOT NULL,
    FechaHora datetime2(0) NOT NULL,
    Registrado datetime2(0) NOT NULL CONSTRAINT DF_Bitacora_Reg DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_BitacoraInasistencia PRIMARY KEY (BitacoraID),
    CONSTRAINT FK_Bitacora_Cita FOREIGN KEY (CitaID) REFERENCES dbo.Cita (CitaID)
);
GO

CREATE TABLE facturacion.Factura (
    FacturaID int IDENTITY(1,1) NOT NULL,
    Numero AS ('001-001-' + RIGHT('000000000' + CONVERT(varchar(12), 1200 + FacturaID), 9)) PERSISTED,
    CitaID int NOT NULL,
    PacienteID int NOT NULL,
    Fecha datetime2(0) NOT NULL CONSTRAINT DF_Factura_Fecha DEFAULT (SYSDATETIME()),
    Subtotal decimal(10,2) NOT NULL,
    Descuento decimal(10,2) NOT NULL CONSTRAINT DF_Factura_Desc DEFAULT (0),
    IVA decimal(10,2) NOT NULL CONSTRAINT DF_Factura_IVA DEFAULT (0),
    Total decimal(10,2) NOT NULL,
    Estado nvarchar(15) NOT NULL CONSTRAINT DF_Factura_Estado DEFAULT (N'Pendiente'),
    CONSTRAINT PK_Factura PRIMARY KEY (FacturaID),
    CONSTRAINT UQ_Factura_Cita UNIQUE (CitaID),
    CONSTRAINT CK_Factura_Estado CHECK (Estado IN (N'Pendiente', N'Pagada', N'Anulada')),
    CONSTRAINT CK_Factura_Total CHECK (Total = Subtotal - Descuento + IVA AND Total >= 0),
    CONSTRAINT FK_Factura_Cita FOREIGN KEY (CitaID) REFERENCES dbo.Cita (CitaID),
    CONSTRAINT FK_Factura_Paciente FOREIGN KEY (PacienteID) REFERENCES dbo.Paciente (PacienteID)
);
GO

CREATE TABLE facturacion.Pago (
    PagoID int IDENTITY(1,1) NOT NULL,
    FacturaID int NOT NULL,
    Fecha datetime2(0) NOT NULL CONSTRAINT DF_Pago_Fecha DEFAULT (SYSDATETIME()),
    Monto decimal(10,2) NOT NULL,
    Metodo nvarchar(20) NOT NULL,
    CONSTRAINT PK_Pago PRIMARY KEY (PagoID),
    CONSTRAINT CK_Pago_Monto CHECK (Monto > 0),
    CONSTRAINT CK_Pago_Metodo CHECK (Metodo IN (N'Efectivo', N'Transferencia', N'Tarjeta')),
    CONSTRAINT FK_Pago_Factura FOREIGN KEY (FacturaID) REFERENCES facturacion.Factura (FacturaID)
);
GO

-- permisos minimos del rol de la aplicacion (igual que en TeleSaludDB)
GRANT SELECT ON dbo.Convenio TO rol_api;
GRANT SELECT ON dbo.Medico TO rol_api;
GRANT SELECT, INSERT ON dbo.Paciente TO rol_api;
GRANT SELECT, UPDATE ON dbo.Cita TO rol_api;
GO
