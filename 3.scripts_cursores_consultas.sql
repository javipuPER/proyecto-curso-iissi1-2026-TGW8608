USE clinica_medica;

DROP PROCEDURE IF EXISTS resumen_agenda_medico;
DELIMITER //

-- Cursor: recorre las citas de un médico y cuenta las de cada estado.
-- El intervalo es [p_desde, p_hasta): incluye el inicio y excluye el final.
CREATE PROCEDURE resumen_agenda_medico(
    IN p_idMedico INT,
    IN p_desde DATETIME,
    IN p_hasta DATETIME
)
BEGIN
    DECLARE v_fin BOOLEAN DEFAULT FALSE;
    DECLARE v_estado VARCHAR(15);
    DECLARE v_pendientes INT DEFAULT 0;
    DECLARE v_confirmadas INT DEFAULT 0;
    DECLARE v_canceladas INT DEFAULT 0;

    DECLARE cur_citas CURSOR FOR
        SELECT estado FROM Cita
        WHERE idMedico = p_idMedico AND fechaHora >= p_desde AND fechaHora < p_hasta;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = TRUE;

    IF p_desde IS NULL OR p_hasta IS NULL OR p_desde >= p_hasta THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Intervalo de fechas no valido';
    END IF;

    OPEN cur_citas;
    bucle: LOOP
        FETCH cur_citas INTO v_estado;
        IF v_fin THEN
            LEAVE bucle;
        END IF;
        CASE v_estado
            WHEN 'PENDIENTE' THEN SET v_pendientes = v_pendientes + 1;
            WHEN 'CONFIRMADA' THEN SET v_confirmadas = v_confirmadas + 1;
            WHEN 'CANCELADA' THEN SET v_canceladas = v_canceladas + 1;
        END CASE;
    END LOOP;
    CLOSE cur_citas;

    SELECT v_pendientes AS pendientes, v_confirmadas AS confirmadas,
           v_canceladas AS canceladas,
           v_pendientes + v_confirmadas + v_canceladas AS total;
END //

DELIMITER ;

-- RF.01: listado de personas.
SELECT idPersona, nombre, apellidos, dni, fechaNacimiento, email, telefono, direccion
FROM Persona ORDER BY apellidos, nombre;

-- RF.02: listado de pacientes con sus datos personales.
SELECT pa.idPaciente, pe.nombre, pe.apellidos, pa.numeroHistoriaClinica,
       pa.alergias, pa.necesitaHabitacion, pa.observaciones
FROM Paciente pa JOIN Persona pe ON pe.idPersona = pa.idPersona
ORDER BY pa.numeroHistoriaClinica;

-- RF.03: empleados y departamento al que pertenecen.
SELECT e.idEmpleado, pe.nombre, pe.apellidos, d.nombre AS departamento,
       e.fechaAlta, e.salario, e.estado
FROM Empleado e JOIN Persona pe ON pe.idPersona = e.idPersona
JOIN Departamento d ON d.idDepartamento = e.idDepartamento
ORDER BY d.nombre, pe.apellidos;

-- RF.04: directorio de médicos.
SELECT m.idMedico, pe.nombre, pe.apellidos, m.especialidad, m.numeroColegiado, m.turno
FROM Medico m JOIN Empleado e ON e.idEmpleado = m.idEmpleado
JOIN Persona pe ON pe.idPersona = e.idPersona
ORDER BY m.especialidad, pe.apellidos;

-- RF.05: agenda del médico 1 (cambiar el identificador para otro médico).
SELECT c.idCita, c.fechaHora, c.estado, c.motivo, pe.nombre, pe.apellidos
FROM Cita c JOIN Paciente pa ON pa.idPaciente = c.idPaciente
JOIN Persona pe ON pe.idPersona = pa.idPersona
WHERE c.idMedico = 1 ORDER BY c.fechaHora;

-- RF.06: historial de consultas del paciente 1 con el médico responsable.
SELECT co.idConsulta, co.fechaHora, co.diagnostico, co.observaciones,
       CONCAT(pe.nombre, ' ', pe.apellidos) AS medico
FROM Consulta co JOIN Cita c ON c.idCita = co.idCita
JOIN Medico m ON m.idMedico = c.idMedico
JOIN Empleado e ON e.idEmpleado = m.idEmpleado
JOIN Persona pe ON pe.idPersona = e.idPersona
WHERE c.idPaciente = 1 ORDER BY co.fechaHora;

-- RF.07: diagnósticos y medicamentos asociados; incluye diagnósticos sin medicamentos.
SELECT co.idConsulta, c.idPaciente, co.fechaDiagnostico, co.diagnostico,
       co.observacionesDiagnostico, m.nombre AS medicamento, m.dosis
FROM Consulta co JOIN Cita c ON c.idCita = co.idCita
LEFT JOIN ConsultaMedicamento cm ON cm.idConsulta = co.idConsulta
LEFT JOIN Medicamento m ON m.idMedicamento = cm.idMedicamento
ORDER BY co.idConsulta, m.nombre;

-- RF.08: catálogo de medicamentos.
SELECT idMedicamento, nombre, dosis, formaFarmaceutica, precio
FROM Medicamento ORDER BY nombre;

-- Ejemplos adicionales, disponibles después del poblado:
-- SELECT total_citas_paciente(1) AS total;
-- CALL resumen_agenda_medico(1, DATE_SUB(NOW(), INTERVAL 30 DAY), DATE_ADD(NOW(), INTERVAL 30 DAY));
