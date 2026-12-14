-- Opcional: ejecutar después del poblado. No deja cambios en los datos.
USE clinica_medica;
DROP PROCEDURE IF EXISTS probar_reglas_negocio;
DELIMITER //
CREATE PROCEDURE probar_reglas_negocio()
BEGIN
    DECLARE v_error BOOLEAN DEFAULT FALSE;
    DECLARE v_fecha DATETIME;
    DECLARE v_idLejana INT;
    DECLARE v_idProxima INT;
    DECLARE v_idOtra INT;
    DECLARE v_idCitaConsulta INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET v_fecha = DATE_ADD(NOW(),INTERVAL 10 DAY);
    INSERT INTO Cita (idPaciente,idMedico,fechaHora) VALUES (1,1,v_fecha);
    SET v_idLejana = LAST_INSERT_ID();
    -- Otro médico sí puede atender en el mismo instante.
    INSERT INTO Cita (idPaciente,idMedico,fechaHora) VALUES (2,2,v_fecha);
    SET v_idOtra = LAST_INSERT_ID();

    -- RN.05: el mismo médico no puede tener dos citas a la misma hora (INSERT).
    BEGIN
        DECLARE CONTINUE HANDLER FOR 1062 SET v_error = TRUE;
        INSERT INTO Cita (idPaciente,idMedico,fechaHora) VALUES (2,1,v_fecha);
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.05 INSERT';
    END IF;
    SET v_error = FALSE;
    -- RN.05: tampoco se permite crear el conflicto mediante UPDATE.
    BEGIN
        DECLARE CONTINUE HANDLER FOR 1062 SET v_error = TRUE;
        UPDATE Cita SET idMedico = 1 WHERE idCita = v_idOtra;
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.05 UPDATE';
    END IF;
    SELECT 'RN.05 OK: alta y modificacion' AS resultado;

    -- RN.06: cancelar con suficiente antelación sí está permitido.
    CALL cancelar_cita(v_idLejana);
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE idCita=v_idLejana AND estado='CANCELADA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.06 cancelacion permitida';
    END IF;
    INSERT INTO Cita (idPaciente,idMedico,fechaHora)
    VALUES (1,1,DATE_ADD(NOW(), INTERVAL 5 HOUR));
    SET v_idProxima = LAST_INSERT_ID();
    SET v_error = FALSE;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_error = TRUE;
        UPDATE Cita SET estado='CANCELADA' WHERE idCita=v_idProxima;
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.06 UPDATE';
    END IF;
    SET v_error = FALSE;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_error = TRUE;
        INSERT INTO Cita (idPaciente,idMedico,fechaHora,estado)
        VALUES (2,2,DATE_ADD(NOW(),INTERVAL 7 HOUR),'CANCELADA');
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.06 INSERT';
    END IF;
    SET v_error = FALSE;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000' SET v_error = TRUE;
        UPDATE Cita SET fechaHora=DATE_ADD(NOW(),INTERVAL 11 DAY), estado='CANCELADA'
        WHERE idCita=v_idProxima;
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.06 cambio de fecha y cancelacion';
    END IF;
    -- Límite exacto permitido (NOW() y la fecha se evalúan en la misma sentencia).
    INSERT INTO Cita (idPaciente,idMedico,fechaHora,estado)
    VALUES (2,2,DATE_ADD(NOW(),INTERVAL 24 HOUR),'CANCELADA');
    SELECT 'RN.06 OK: cancelacion permitida y prohibida' AS resultado;

    -- RN.07: una cita puede tener una consulta, pero no dos.
    INSERT INTO Cita (idPaciente,idMedico,fechaHora,estado)
    VALUES (3,1,DATE_SUB(NOW(),INTERVAL 10 DAY),'CONFIRMADA');
    SET v_idCitaConsulta = LAST_INSERT_ID();
    INSERT INTO Consulta (idCita,fechaHora,diagnostico,fechaDiagnostico)
    VALUES (v_idCitaConsulta,DATE_SUB(NOW(),INTERVAL 10 DAY),'Prueba',CURDATE());
    SET v_error = FALSE;
    BEGIN
        DECLARE CONTINUE HANDLER FOR 1062 SET v_error = TRUE;
        INSERT INTO Consulta (idCita,fechaHora,diagnostico,fechaDiagnostico)
        VALUES (v_idCitaConsulta,NOW(),'Duplicado',CURDATE());
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.07 consulta duplicada';
    END IF;
    SET v_error = FALSE;
    BEGIN
        DECLARE CONTINUE HANDLER FOR 1452 SET v_error = TRUE;
        INSERT INTO Consulta (idCita,fechaHora,diagnostico,fechaDiagnostico)
        VALUES (-1,NOW(),'Sin cita',CURDATE());
    END;
    IF NOT v_error THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'FALLO RN.07 cita inexistente';
    END IF;
    SELECT 'RN.07 OK: consulta unica y cita obligatoria' AS resultado;
    ROLLBACK;
END //
DELIMITER ;
CALL probar_reglas_negocio();
DROP PROCEDURE probar_reglas_negocio;
