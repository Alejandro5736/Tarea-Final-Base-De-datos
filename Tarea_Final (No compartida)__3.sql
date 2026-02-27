CREATE OR REPLACE FUNCTION FN_OBTENER_AGENCIA(p_id_huesped NUMBER) RETURN VARCHAR2 IS
    v_nombre VARCHAR2(100);
BEGIN
    SELECT a.nom_agencia INTO v_nombre
    FROM huesped h JOIN agencia a ON h.id_agencia = a.id_agencia
    WHERE h.id_huesped = p_id_huesped;
    RETURN v_nombre;
EXCEPTION WHEN OTHERS THEN RETURN 'SIN AGENCIA';
END;
/

CREATE OR REPLACE FUNCTION FN_MONTO_CONSUMOS(p_id_huesped NUMBER) RETURN NUMBER IS
    v_monto NUMBER;
BEGIN
    SELECT NVL(monto_consumos, 0) INTO v_monto 
    FROM TOTAL_CONSUMOS 
    WHERE id_huesped = p_id_huesped;
    RETURN v_monto;
EXCEPTION WHEN OTHERS THEN RETURN 0;
END;
/