TRUNCATE TABLE detalle_diario_huespedes;


UPDATE reserva 
SET ingreso = TO_DATE('15/08/2021', 'DD/MM/YYYY'), 
    estadia = 3 
WHERE id_huesped = 340006;


DELETE FROM consumo WHERE id_huesped = 340006 AND monto = 1500;
INSERT INTO consumo (id_consumo, id_reserva, id_huesped, monto) 
VALUES ((SELECT NVL(MAX(id_consumo), 0) + 1 FROM consumo), 1587, 340006, 1500);


COMMIT;


BEGIN
    PRC_CALCULO_PAGOS_DIARIOS(TO_DATE('18/08/2021', 'DD/MM/YYYY'), 915);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error detectado: ' || SQLERRM);
END;
/


SET LINESIZE 200
COLUMN NOMBRE FORMAT A25
COLUMN TOTAL FORMAT $9,999,999

PROMPT REPORTE FINAL: HUÉSPED 340006
SELECT id_huesped, nombre, agencia, alojamiento, consumos, total
FROM detalle_diario_huespedes
WHERE id_huesped = 340006;

PROMPT RESUMEN GLOBAL (Sincronizado con Trigger)
SELECT 
    NVL(agencia, 'TOTAL GENERAL') as AGENCIA,
    COUNT(id_huesped) as CANT,
    SUM(total) as TOTAL_RECAUDADO
FROM detalle_diario_huespedes
GROUP BY ROLLUP(agencia);