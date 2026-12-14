USE clinica_medica;

-- Datos totalmente ficticios. Ejecutar una vez después de crear las tablas y triggers.
-- Las fechas de cita se calculan respecto al instante de ejecución.
START TRANSACTION;
SET @base = NOW();

INSERT INTO Persona (idPersona,nombre,apellidos,dni,fechaNacimiento,email,telefono,direccion) VALUES
(1,'Ana','Ruiz Martín','00000001R','1995-03-10','ana@example.com','600000001','Dirección ficticia 1'),
(2,'Pablo','López Gil','00000002W','1988-07-12','pablo@example.com','600000002','Dirección ficticia 2'),
(3,'Laura','García Pérez','00000003A','1981-05-20','laura@example.com','600000003','Dirección ficticia 3'),
(4,'Daniel','Soto Díaz','00000004G','1985-11-02','daniel@example.com','600000004','Dirección ficticia 4'),
(5,'Marta','Vega Romero','00000005M','1992-01-15','marta@example.com','600000005','Dirección ficticia 5'),
(6,'Luis','Castro León','00000006Y','2001-08-03','luis@example.com','600000006','Dirección ficticia 6');

INSERT INTO Paciente (idPaciente,idPersona,numeroHistoriaClinica,alergias,observaciones,necesitaHabitacion) VALUES
(1,1,'HC-001','Polen',NULL,FALSE),
(2,2,'HC-002',NULL,'Paciente de seguimiento',FALSE),
(3,6,'HC-003',NULL,NULL,TRUE);

INSERT INTO Departamento (idDepartamento,nombre,descripcion) VALUES
(1,'Medicina general','Atención médica general'),
(2,'Administración','Gestión de la clínica'),
(3,'Dermatología','Atención dermatológica');

INSERT INTO Empleado (idEmpleado,idPersona,idDepartamento,fechaAlta,salario,estado) VALUES
(1,3,1,'2020-01-10',2700.00,'ACTIVO'),
(2,4,3,'2021-09-01',2800.00,'ACTIVO'),
(3,5,2,'2022-03-01',1500.00,'ACTIVO');

INSERT INTO Medico (idMedico,idEmpleado,especialidad,numeroColegiado,turno) VALUES
(1,1,'Medicina general','COL-001','MAÑANA'),
(2,2,'Dermatología','COL-002','TARDE');

INSERT INTO Cita (idCita,idPaciente,idMedico,fechaHora,estado,motivo,observaciones) VALUES
(1,1,1,DATE_SUB(@base,INTERVAL 3 DAY),'CONFIRMADA','Revisión',NULL),
(2,2,2,DATE_SUB(@base,INTERVAL 2 DAY),'CONFIRMADA','Consulta de seguimiento',NULL),
(3,1,1,DATE_ADD(@base,INTERVAL 2 DAY),'PENDIENTE','Revisión futura',NULL),
(4,3,1,DATE_ADD(@base,INTERVAL 6 HOUR),'CONFIRMADA','Primera visita',NULL),
(5,2,2,DATE_ADD(@base,INTERVAL 4 DAY),'CANCELADA','Revisión','Cancelación anticipada'),
(6,1,2,DATE_ADD(@base,INTERVAL 2 DAY),'PENDIENTE','Valoración',NULL);

INSERT INTO Consulta (idConsulta,idCita,fechaHora,diagnostico,fechaDiagnostico,observaciones,observacionesDiagnostico) VALUES
(1,1,DATE_SUB(@base,INTERVAL 3 DAY),'Diagnóstico de ejemplo A',DATE(DATE_SUB(@base,INTERVAL 3 DAY)),
 'Consulta de prueba','Datos académicos ficticios'),
(2,2,DATE_SUB(@base,INTERVAL 2 DAY),'Diagnóstico de ejemplo B',DATE(DATE_SUB(@base,INTERVAL 2 DAY)),
 'Consulta de seguimiento','Datos académicos ficticios');

INSERT INTO Medicamento (idMedicamento,nombre,dosis,formaFarmaceutica,precio) VALUES
(1,'Medicamento A','10 mg','COMPRIMIDO',3.50),
(2,'Medicamento B','5 mg','CAPSULA',4.90),
(3,'Medicamento C','100 ml','JARABE',6.25),
(4,'Medicamento D','1 ampolla','INYECTABLE',12.00);

INSERT INTO ConsultaMedicamento (idConsulta,idMedicamento) VALUES (1,1),(1,2),(2,1);
COMMIT;
