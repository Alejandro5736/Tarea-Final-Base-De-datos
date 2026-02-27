-- ============================================================
-- BLOQUE 5: EJECUCIÓN Y GENERACIÓN DE REPORTES
-- ============================================================

-- 1. Inserción de prueba para asegurar que el trigger (Bloque 1) funcione
-- (Opcional, según lo que tengas en tu archivo actual)
DELETE FROM consumo WHERE id_huesped = 340006 AND monto = 150;
INSERT INTO consumo (id_consumo, id_reserva, id_huesped, monto) 
VALUES ((SELECT NVL(MAX(id_consumo),0) + 1 FROM consumo), 1587, 340006, 150);

-- 2. Ejecución del procedimiento principal
BEGIN
    PRC_CALCULO_PAGOS_DIARIOS(TO_DATE('18/08/2021', 'DD/MM/YYYY'), 915);
END;
/

-- 3. Configuración de visualización para SQL*Plus / Oracle SQL Developer
SET LINESIZE 200
SET PAGESIZE 50
COLUMN NOMBRE FORMAT A30
COLUMN AGENCIA FORMAT A20
COLUMN ALOJAMIENTO FORMAT $999,999,999
COLUMN TOTAL FORMAT $999,999,999

-- 4. Reporte Detallado (Consulta Principal)
PROMPT REPORTE DETALLADO DE PAGOS POR HUESPED
SELECT 
    id_huesped, 
    nombre, 
    agencia, 
    alojamiento, 
    consumos, 
    tours, 
    subtotal_pago, 
    descuentos_agencia, 
    total
FROM detalle_diario_huespedes
ORDER BY total DESC;

-- 5. Reporte de Agregación con Totales (Uso de ROLLUP)
PROMPT RESUMEN DE RECAUDACION POR AGENCIA
SELECT 
    NVL(agencia, 'TOTAL GENERAL') as AGENCIA,
    COUNT(id_huesped) as CANT_HUESPEDES,
    SUM(alojamiento) as TOTAL_ALOJAMIENTO,
    SUM(total) as TOTAL_RECAUDADO
FROM detalle_diario_huespedes
GROUP BY ROLLUP(agencia);

-- 6. Verificación de errores
SELECT * FROM reg_errores;