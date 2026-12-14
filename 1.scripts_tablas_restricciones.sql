-- Instalación limpia de la BD académica. ATENCIÓN: elimina las tablas anteriores.
CREATE DATABASE IF NOT EXISTS clinica_medica
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinica_medica;

DROP TABLE IF EXISTS ConsultaMedicamento;
DROP TABLE IF EXISTS Medicamento;
DROP TABLE IF EXISTS Consulta;
DROP TABLE IF EXISTS Cita;
DROP TABLE IF EXISTS Medico;
DROP TABLE IF EXISTS Empleado;
DROP TABLE IF EXISTS Departamento;
DROP TABLE IF EXISTS Paciente;
DROP TABLE IF EXISTS Persona;

CREATE TABLE Persona (
    idPersona INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    dni CHAR(9) NOT NULL,
    fechaNacimiento DATE NOT NULL,
    email VARCHAR(120) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    CONSTRAINT uq_persona_dni UNIQUE (dni)
) ENGINE=InnoDB;

CREATE TABLE Paciente (
    idPaciente INT AUTO_INCREMENT PRIMARY KEY,
    idPersona INT NOT NULL,
    numeroHistoriaClinica VARCHAR(20) NOT NULL,
    alergias VARCHAR(255),
    observaciones TEXT,
    necesitaHabitacion BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_paciente_persona UNIQUE (idPersona),
    CONSTRAINT uq_paciente_historia UNIQUE (numeroHistoriaClinica),
    CONSTRAINT fk_paciente_persona FOREIGN KEY (idPersona) REFERENCES Persona(idPersona),
    CONSTRAINT chk_paciente_habitacion CHECK (necesitaHabitacion IN (0,1))
) ENGINE=InnoDB;

CREATE TABLE Departamento (
    idDepartamento INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE Empleado (
    idEmpleado INT AUTO_INCREMENT PRIMARY KEY,
    idPersona INT NOT NULL,
    idDepartamento INT NOT NULL,
    fechaAlta DATE NOT NULL,
    salario DECIMAL(10,2) NOT NULL,
    estado ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT uq_empleado_persona UNIQUE (idPersona),
    CONSTRAINT fk_empleado_persona FOREIGN KEY (idPersona) REFERENCES Persona(idPersona),
    CONSTRAINT fk_empleado_departamento FOREIGN KEY (idDepartamento) REFERENCES Departamento(idDepartamento),
    CONSTRAINT chk_empleado_salario CHECK (salario >= 0),
    CONSTRAINT chk_empleado_estado CHECK (estado IN ('ACTIVO','INACTIVO'))
) ENGINE=InnoDB;

CREATE TABLE Medico (
    idMedico INT AUTO_INCREMENT PRIMARY KEY,
    idEmpleado INT NOT NULL,
    especialidad VARCHAR(100) NOT NULL,
    numeroColegiado VARCHAR(30) NOT NULL,
    turno VARCHAR(30) NOT NULL,
    CONSTRAINT uq_medico_empleado UNIQUE (idEmpleado),
    CONSTRAINT uq_medico_colegiado UNIQUE (numeroColegiado),
    CONSTRAINT fk_medico_empleado FOREIGN KEY (idEmpleado) REFERENCES Empleado(idEmpleado)
) ENGINE=InnoDB;

CREATE TABLE Cita (
    idCita INT AUTO_INCREMENT PRIMARY KEY,
    idPaciente INT NOT NULL,
    idMedico INT NOT NULL,
    fechaHora DATETIME NOT NULL,
    estado ENUM('PENDIENTE','CONFIRMADA','CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    motivo VARCHAR(255),
    observaciones TEXT,
    CONSTRAINT fk_cita_paciente FOREIGN KEY (idPaciente) REFERENCES Paciente(idPaciente),
    CONSTRAINT fk_cita_medico FOREIGN KEY (idMedico) REFERENCES Medico(idMedico),
    -- RN.05: un médico no puede tener dos citas en el mismo instante.
    CONSTRAINT uq_cita_medico_fecha UNIQUE (idMedico, fechaHora),
    CONSTRAINT chk_cita_estado CHECK (estado IN ('PENDIENTE','CONFIRMADA','CANCELADA'))
) ENGINE=InnoDB;

CREATE TABLE Consulta (
    idConsulta INT AUTO_INCREMENT PRIMARY KEY,
    idCita INT NOT NULL,
    fechaHora DATETIME NOT NULL,
    diagnostico VARCHAR(255) NOT NULL,
    fechaDiagnostico DATE NOT NULL,
    observaciones TEXT,
    observacionesDiagnostico TEXT,
    -- RN.07: cada consulta tiene una cita y cada cita admite como máximo una consulta.
    CONSTRAINT uq_consulta_cita UNIQUE (idCita),
    CONSTRAINT fk_consulta_cita FOREIGN KEY (idCita) REFERENCES Cita(idCita)
) ENGINE=InnoDB;

CREATE TABLE Medicamento (
    idMedicamento INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    dosis VARCHAR(60) NOT NULL,
    formaFarmaceutica ENUM('COMPRIMIDO','CAPSULA','JARABE','INYECTABLE','OTRA') NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_medicamento_precio CHECK (precio >= 0),
    CONSTRAINT chk_medicamento_forma CHECK (formaFarmaceutica IN
        ('COMPRIMIDO','CAPSULA','JARABE','INYECTABLE','OTRA'))
) ENGINE=InnoDB;

-- Tabla puente de la asociación N:M, no es una novena entidad conceptual.
CREATE TABLE ConsultaMedicamento (
    idConsulta INT NOT NULL,
    idMedicamento INT NOT NULL,
    PRIMARY KEY (idConsulta, idMedicamento),
    CONSTRAINT fk_cm_consulta FOREIGN KEY (idConsulta) REFERENCES Consulta(idConsulta),
    CONSTRAINT fk_cm_medicamento FOREIGN KEY (idMedicamento) REFERENCES Medicamento(idMedicamento)
) ENGINE=InnoDB;
