USE clinica_medica;

DROP FUNCTION IF EXISTS total_citas_paciente;
DROP PROCEDURE IF EXISTS cancelar_cita;
DROP PROCEDURE IF EXISTS registrar_cita;

DELIMITER //

-- Cuenta todas las citas de un paciente, incluidas las canceladas.
CREATE FUNCTION total_citas_paciente(p_idPaciente INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT;
    SELECT COUNT(*) INTO v_total
    FROM Cita WHERE idPaciente = p_idPaciente;
    RETURN v_total;
END //

-- Alta de cita. Las FK y la restricción UNIQUE validan los datos.
CREATE PROCEDURE registrar_cita(
    IN p_idPaciente INT,
    IN p_idMedico INT,
    IN p_fechaHora DATETIME,
    IN p_motivo VARCHAR(255)
)
BEGIN
    INSERT INTO Cita (idPaciente, idMedico, fechaHora, estado, motivo)
    VALUES (p_idPaciente, p_idMedico, p_fechaHora, 'PENDIENTE', p_motivo);
    SELECT LAST_INSERT_ID() AS idCitaCreada;
END //

-- Cancela la cita si existe. El trigger aplica la RN.06.
CREATE PROCEDURE cancelar_cita(IN p_idCita INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Cita WHERE idCita = p_idCita) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La cita no existe';
    END IF;
    UPDATE Cita SET estado = 'CANCELADA' WHERE idCita = p_idCita;
END //

DELIMITER ;
