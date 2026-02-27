CREATE OR REPLACE PACKAGE PKG_GESTION_COBROS IS
    FUNCTION F_MONTO_TOURS(p_id_huesped NUMBER) RETURN NUMBER;
END PKG_GESTION_COBROS;
/

CREATE OR REPLACE PACKAGE BODY PKG_GESTION_COBROS IS
    FUNCTION F_MONTO_TOURS(p_id_huesped NUMBER) RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT NVL(SUM(t.valor_tour * ht.num_personas), 0) INTO v_total
        FROM huesped_tour ht
        JOIN tour t ON ht.id_tour = t.id_tour
        WHERE ht.id_huesped = p_id_huesped;
        RETURN v_total;
    EXCEPTION WHEN OTHERS THEN RETURN 0;
    END F_MONTO_TOURS;
END PKG_GESTION_COBROS;
/