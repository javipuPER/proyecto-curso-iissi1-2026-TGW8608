USE clinica_medica;

DROP TRIGGER IF EXISTS comprobar_cancelacion_insert;
DROP TRIGGER IF EXISTS comprobar_cancelacion_update;

DELIMITER //

-- RN.06: también se comprueba al insertar directamente una cita cancelada.
CREATE TRIGGER comprobar_cancelacion_insert
BEFORE INSERT ON Cita
FOR EACH ROW
BEGIN
    IF NEW.estado = 'CANCELADA' AND NEW.fechaHora < DATE_ADD(NOW(), INTERVAL 24 HOUR) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita debe cancelarse con al menos 24 horas de antelacion';
    END IF;
END //

-- RN.06: al cancelar, se comprueba la fecha anterior y la nueva.
-- Así no se puede eludir la regla cambiando la fecha y cancelando en el mismo UPDATE.
CREATE TRIGGER comprobar_cancelacion_update
BEFORE UPDATE ON Cita
FOR EACH ROW
BEGIN
    IF NEW.estado = 'CANCELADA' AND OLD.estado <> 'CANCELADA' AND
       (OLD.fechaHora < DATE_ADD(NOW(), INTERVAL 24 HOUR) OR
        NEW.fechaHora < DATE_ADD(NOW(), INTERVAL 24 HOUR)) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cita debe cancelarse con al menos 24 horas de antelacion';
    END IF;
END //

DELIMITER ;
