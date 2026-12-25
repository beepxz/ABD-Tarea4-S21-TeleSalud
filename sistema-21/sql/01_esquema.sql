-- 01: esquema del sistema S21 TeleSalud en PostgreSQL 16
-- 7 tablas relacionadas: convenio, medico, paciente, cita, bitacora_inasistencia,
-- factura y pago (las dos ultimas en el esquema facturacion)
-- uso: psql -h localhost -U s21_app -d telesalud -v ON_ERROR_STOP=1 -f sql/01_esquema.sql

CREATE SCHEMA facturacion;

CREATE TABLE convenio (
    convenio_id  int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre       varchar(80) NOT NULL UNIQUE,
    descuento    numeric(5,2) NOT NULL CHECK (descuento BETWEEN 0 AND 100)
);

CREATE TABLE medico (
    medico_id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        varchar(120) NOT NULL,
    especialidad  varchar(60) NOT NULL,
    tarifa        numeric(10,2) NOT NULL CHECK (tarifa > 0),
    activo        boolean NOT NULL DEFAULT true
);

CREATE TABLE paciente (
    paciente_id  int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hc           varchar(10) GENERATED ALWAYS AS ('HC-' || lpad((1000 + paciente_id)::text, 6, '0')) STORED,
    nombres      varchar(80) NOT NULL,
    apellidos    varchar(80) NOT NULL,
    nacimiento   date NOT NULL,
    sexo         char(1) NOT NULL CHECK (sexo IN ('M', 'F')),
    telefono     varchar(15),
    email        varchar(120),
    ciudad       varchar(60) NOT NULL,
    convenio_id  int NOT NULL REFERENCES convenio (convenio_id),
    activo       boolean NOT NULL DEFAULT true,
    creado_en    timestamp(0) NOT NULL DEFAULT now()
);

CREATE TABLE cita (
    cita_id       int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    paciente_id   int NOT NULL REFERENCES paciente (paciente_id),
    medico_id     int NOT NULL REFERENCES medico (medico_id),
    fecha_hora    timestamp(0) NOT NULL,
    duracion_min  smallint NOT NULL DEFAULT 30 CHECK (duracion_min BETWEEN 10 AND 120),
    modalidad     varchar(20) NOT NULL CHECK (modalidad IN ('Presencial', 'Videoconsulta')),
    motivo        varchar(200) NOT NULL,
    estado        varchar(20) NOT NULL DEFAULT 'Programada'
                  CHECK (estado IN ('Programada', 'Atendida', 'No asistió', 'Cancelada')),
    sala          varchar(30),
    creada_en     timestamp(0) NOT NULL DEFAULT now()
);
CREATE INDEX ix_cita_medico_fecha ON cita (medico_id, fecha_hora);
CREATE INDEX ix_cita_paciente_fecha ON cita (paciente_id, fecha_hora);
CREATE INDEX ix_cita_estado_fecha ON cita (estado, fecha_hora);

CREATE TABLE bitacora_inasistencia (
    bitacora_id  int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cita_id      int NOT NULL REFERENCES cita (cita_id),
    paciente     varchar(170) NOT NULL,
    fecha_hora   timestamp(0) NOT NULL,
    registrado   timestamp(0) NOT NULL DEFAULT now()
);

CREATE TABLE facturacion.factura (
    factura_id   int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    numero       varchar(20) GENERATED ALWAYS AS ('001-001-' || lpad((1200 + factura_id)::text, 9, '0')) STORED,
    cita_id      int NOT NULL UNIQUE REFERENCES cita (cita_id),
    paciente_id  int NOT NULL REFERENCES paciente (paciente_id),
    fecha        timestamp(0) NOT NULL DEFAULT now(),
    subtotal     numeric(10,2) NOT NULL,
    descuento    numeric(10,2) NOT NULL DEFAULT 0,
    iva          numeric(10,2) NOT NULL DEFAULT 0,
    total        numeric(10,2) NOT NULL,
    estado       varchar(15) NOT NULL DEFAULT 'Pendiente' CHECK (estado IN ('Pendiente', 'Pagada', 'Anulada')),
    CONSTRAINT ck_factura_total CHECK (total = subtotal - descuento + iva AND total >= 0)
);

CREATE TABLE facturacion.pago (
    pago_id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    factura_id  int NOT NULL REFERENCES facturacion.factura (factura_id),
    fecha       timestamp(0) NOT NULL DEFAULT now(),
    monto       numeric(10,2) NOT NULL CHECK (monto > 0),
    metodo      varchar(20) NOT NULL CHECK (metodo IN ('Efectivo', 'Transferencia', 'Tarjeta'))
);
