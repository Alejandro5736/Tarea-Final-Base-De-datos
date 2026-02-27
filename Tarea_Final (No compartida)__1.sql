CREATE OR REPLACE TRIGGER TRG_ACTUALIZA_TOTAL_CONSUMO
AFTER INSERT OR UPDATE OR DELETE ON CONSUMO
FOR EACH ROW
DECLARE
    v_existe NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_existe FROM TOTAL_CONSUMOS 
    WHERE id_huesped = NVL(:NEW.id_huesped, :OLD.id_huesped);

    IF INSERTING THEN
        IF v_existe > 0 THEN
            UPDATE TOTAL_CONSUMOS SET monto_consumos = monto_consumos + :NEW.monto
            WHERE id_huesped = :NEW.id_huesped;
        ELSE
            INSERT INTO TOTAL_CONSUMOS (id_huesped, monto_consumos) 
            VALUES (:NEW.id_huesped, :NEW.monto);
        END IF;
    ELSIF UPDATING THEN
        UPDATE TOTAL_CONSUMOS 
        SET monto_consumos = monto_consumos - :OLD.monto + :NEW.monto
        WHERE id_huesped = :NEW.id_huesped;
    ELSIF DELETING THEN
        UPDATE TOTAL_CONSUMOS 
        SET monto_consumos = monto_consumos - :OLD.monto
        WHERE id_huesped = :OLD.id_huesped;
    END IF;
END;
/