CREATE OR REPLACE PROCEDURE PRC_CALCULO_PAGOS_DIARIOS(
    p_fecha_proc DATE,
    p_valor_dlr  NUMBER
) IS
    CURSOR c_huespedes IS
        SELECT h.id_huesped, 
               h.nom_huesped || ' ' || h.appat_huesped as nombre_completo,
               r.id_reserva, 
               MAX(r.estadia) as estadia, 
               SUM(hab.valor_habitacion) as v_hab, 
               SUM(hab.valor_minibar) as v_mini,
               (SELECT COUNT(*) FROM detalle_reserva dr2 WHERE dr2.id_reserva = r.id_reserva) as cant_pers
        FROM huesped h
        JOIN reserva r ON h.id_huesped = r.id_huesped
        JOIN detalle_reserva dr ON r.id_reserva = dr.id_reserva 
        JOIN habitacion hab ON dr.id_habitacion = hab.id_habitacion
        WHERE TRUNC(r.ingreso + r.estadia) = TRUNC(p_fecha_proc)
        GROUP BY h.id_huesped, h.nom_huesped, h.appat_huesped, r.id_reserva;

    v_agencia_nom    VARCHAR2(100);
    v_consumos_usd   NUMBER;
    v_tours_usd      NUMBER;
    v_aloj_usd       NUMBER;
    v_subtotal_usd   NUMBER;
    v_desc_agencia   NUMBER;
BEGIN
    -- Limpiar resultados anteriores
    DELETE FROM detalle_diario_huespedes;
    
    FOR reg IN c_huespedes LOOP
        -- Obtener datos externos
        v_agencia_nom  := FN_OBTENER_AGENCIA(reg.id_huesped);
        v_consumos_usd := FN_MONTO_CONSUMOS(reg.id_huesped);
        v_tours_usd    := PKG_GESTION_COBROS.F_MONTO_TOURS(reg.id_huesped);
        
        -- Cálculo alojamiento
        v_aloj_usd := (reg.v_hab + reg.v_mini) * reg.estadia;
        
        -- Subtotal Pago (Alojamiento + Consumos + Tours + Cargo Persona)
        v_subtotal_usd := v_aloj_usd + v_consumos_usd + v_tours_usd + ((reg.cant_pers * 35000) / p_valor_dlr);
        
        -- Descuento Agencia
        IF v_agencia_nom = 'VIAJES ALBERTI' THEN
            v_desc_agencia := v_subtotal_usd * 0.12;
        ELSE
            v_desc_agencia := 0;
        END IF;

        INSERT INTO detalle_diario_huespedes (
            id_huesped, nombre, agencia, alojamiento, consumos, tours, 
            subtotal_pago, descuento_consumos, descuentos_agencia, total
        ) VALUES (
            reg.id_huesped, reg.nombre_completo, v_agencia_nom,
            ROUND(v_aloj_usd * p_valor_dlr),
            ROUND(v_consumos_usd * p_valor_dlr),
            ROUND(v_tours_usd * p_valor_dlr),
            ROUND(v_subtotal_usd * p_valor_dlr),
            0,
            ROUND(v_desc_agencia * p_valor_dlr),
            ROUND((v_subtotal_usd - v_desc_agencia) * p_valor_dlr)
        );
    END LOOP;
    COMMIT;
END;
/