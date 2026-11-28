USE dw_estrella_jardineria;
-- VALIDACIONES COMPLETAS DEL DATA MART

-- INTEGRIDAD REFERENCIAL Y DE LLAVES (MODELO DIMENSIONAL)
SELECT '1.1 - Sin Cliente' AS prueba, COUNT(*) AS errores_encontrados
FROM fact_detallepedido f
LEFT JOIN dim_cliente c ON f.sk_cliente = c.sk_cliente
WHERE c.sk_cliente IS NULL

UNION ALL
SELECT '1.1 - Sin Producto', COUNT(*)
FROM fact_detallepedido f
LEFT JOIN dim_producto p ON f.sk_producto = p.sk_producto
WHERE p.sk_producto IS NULL

UNION ALL
SELECT '1.1 - Sin Fecha Pedido', COUNT(*)
FROM fact_detallepedido f
LEFT JOIN dim_tiempo t ON f.sk_fecha_pedido = t.sk_tiempo
WHERE t.sk_tiempo IS NULL

UNION ALL
SELECT '1.1 - Sin Fecha Esperada', COUNT(*)
FROM fact_detallepedido f
LEFT JOIN dim_tiempo t ON f.sk_fecha_esperada = t.sk_tiempo
WHERE t.sk_tiempo IS NULL

UNION ALL
SELECT '1.1 - Sin Fecha Entrega', COUNT(*)
FROM fact_detallepedido f
LEFT JOIN dim_tiempo t ON f.sk_fecha_entrega = t.sk_tiempo
WHERE t.sk_tiempo IS NULL;

-- validación de esos 103 son pedidos sin entregar
SELECT estado, COUNT(*) AS cantidad,
       SUM(sk_fecha_entrega IS NULL) AS sin_fecha_entrega
FROM fact_detallepedido
GROUP BY estado;

-- ¿Hay alguno con fecha pero que no existe en dim_tiempo?
SELECT COUNT(*) AS errores_reales
FROM fact_detallepedido f
LEFT JOIN dim_tiempo t ON f.sk_fecha_entrega = t.sk_tiempo
WHERE f.sk_fecha_entrega IS NOT NULL AND t.sk_tiempo IS NULL;

-- UNICIDAD DE LLAVES
-- dim tiempo
SELECT '1.2 - Fechas duplicadas en dim_tiempo' AS prueba, COUNT(*) AS errores_encontrados
FROM (SELECT fecha FROM dim_tiempo GROUP BY fecha HAVING COUNT(*) > 1) AS dup
UNION ALL
SELECT '1.2 - sk_tiempo duplicados', COUNT(*)
FROM (SELECT sk_tiempo FROM dim_tiempo GROUP BY sk_tiempo HAVING COUNT(*) > 1) AS dup2
UNION ALL
-- dim cliente
SELECT '1.2 - id_cliente duplicado', COUNT(*)
FROM (SELECT id_cliente FROM dim_cliente GROUP BY id_cliente HAVING COUNT(*) > 1) AS dup3
UNION ALL
SELECT '1.2 - sk_cliente duplicado', COUNT(*)
FROM (SELECT sk_cliente FROM dim_cliente GROUP BY sk_cliente HAVING COUNT(*) > 1) AS dup4
UNION ALL
-- dim producto
SELECT '1.2 - ID_producto duplicado', COUNT(*)
FROM (SELECT ID_producto FROM dim_producto GROUP BY ID_producto HAVING COUNT(*) > 1) AS dup5
UNION ALL
SELECT '1.2 - sk_producto duplicado', COUNT(*)
FROM (SELECT sk_producto FROM dim_producto GROUP BY sk_producto HAVING COUNT(*) > 1) AS dup6;

-- MANEJO DE NULOS

SELECT '1.3 - Nulos en Fact' AS prueba,
    COUNT(*) AS total_registros_fact,
    SUM(sk_cliente IS NULL) AS nulos_sk_cliente,
    SUM(sk_producto IS NULL) AS nulos_sk_producto,
    SUM(sk_fecha_pedido IS NULL) AS nulos_sk_fecha_pedido,
    SUM(cantidad IS NULL) AS nulos_cantidad,
    SUM(total IS NULL) AS nulos_total,
    SUM(precio_unidad IS NULL) AS nulos_precio
FROM fact_detallepedido;

-- RECONCILIACIÓN Y CUADRE DE CIFRAS (COMPLETITUD Y EXACTITUD)

-- CONTEO DE REGISTROS

SELECT '2.1 - Staging Detalle' AS origen, COUNT(*) AS total_registros FROM staging_db.stg_detalle_pedido
UNION ALL
SELECT '2.1 - Fact Data Mart', COUNT(*) FROM dw_estrella_jardineria.fact_detallepedido
UNION ALL
SELECT '2.1 - Staging Cliente', COUNT(*) FROM staging_db.stg_cliente
UNION ALL
SELECT '2.1 - Dim Cliente', COUNT(*) FROM dw_estrella_jardineria.dim_cliente
UNION ALL
SELECT '2.1 - Staging Producto', COUNT(*) FROM staging_db.stg_producto
UNION ALL
SELECT '2.1 - Dim Producto', COUNT(*) FROM dw_estrella_jardineria.dim_producto;

-- 2.2 SUMATORIAS DE MÉTRICAS

SELECT '2.2 - Staging' AS origen,
    SUM(cantidad * precio_unidad) AS total_ventas,
    SUM(cantidad) AS total_cantidad_vendida
FROM staging_db.stg_detalle_pedido

UNION ALL

SELECT '2.2 - Data Mart',
    SUM(total),
    SUM(cantidad)
FROM dw_estrella_jardineria.fact_detallepedido;

-- PRUEBAS DE GRANULARIDAD
-- GRANULARIDAD DE LA FACT

SELECT '3.1 - Grano Duplicado' AS prueba,
    id_pedido,
    id_detalle_pedido,
    COUNT(*) AS veces_repetido
FROM fact_detallepedido
GROUP BY id_pedido, id_detalle_pedido
HAVING COUNT(*) > 1;

-- REGLAS DEL NEGOCIO Y CONSISTENCIA TEMPORAL

-- LÓGICA DE SLOWLY CHANGING DIMENSIONS (SCD)

SELECT '4.1 - SCD Cliente Duplicado' AS prueba, id_cliente, COUNT(*) AS veces
FROM dim_cliente
GROUP BY id_cliente
HAVING COUNT(*) > 1;

SELECT '4.1 - SCD Ciudad Desactualizada' AS prueba,
    d.id_cliente,
    d.ciudad AS ciudad_en_datamart,
    s.ciudad AS ciudad_en_staging
FROM dim_cliente d
JOIN staging_db.stg_cliente s ON d.id_cliente = s.ID_cliente_hash
WHERE d.ciudad <> s.ciudad;

-- CONSISTENCIA DE FECHAS

-- A: Fechas futuras
SELECT '4.2 - Fecha Futura' AS prueba, sk_tiempo, fecha
FROM dim_tiempo
WHERE fecha > CURDATE();
-- B: Mes y año inválidos
SELECT '4.2 - Mes/Anio Invalido' AS prueba, sk_tiempo, fecha, anio, mes
FROM dim_tiempo
WHERE mes < 1 OR mes > 12 OR anio < 2000 OR anio > YEAR(CURDATE()) + 1;
-- C: Días negativos en la fact
SELECT '4.2 - Dias Negativos' AS prueba, id_fact_detalle_pedido, dias_entrega, dias_espera
FROM fact_detallepedido
WHERE dias_entrega < 0 OR dias_espera < 0;

-- REGLAS DE DOMINIO
SELECT '4.3 - Cantidad o Total Negativo' AS prueba, id_fact_detalle_pedido, cantidad, total
FROM fact_detallepedido
WHERE cantidad <= 0 OR total < 0;

SELECT '4.3 - Total Mal Calculado' AS prueba, id_fact_detalle_pedido, cantidad, precio_unidad, total,
    ROUND(cantidad * precio_unidad, 2) AS total_esperado
FROM fact_detallepedido
WHERE ROUND(total, 2) <> ROUND(cantidad * precio_unidad, 2);

SELECT '4.3 - Estado Invalido' AS prueba, id_fact_detalle_pedido, estado
FROM fact_detallepedido
WHERE estado IS NULL OR estado = '';


-- SECCIÓN 5: PRUEBAS DE CONSUMO Y RENDIMIENTO (UAT)
-- Objetivo: Simular lo que vería el usuario final en un dashboard
-- y verificar que responde rápido.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 5.1 VALIDACIÓN DE AGREGACIONES
-- ¿Qué valida? Que al agrupar por categoría, mes o país, la suma total
-- siga siendo la misma que la suma total de la fact.
-- Es la prueba que demuestra que el Data Mart sirve para reportes.
-- ----------------------------------------------------------------------------
-- Agregación 1: Ventas por Categoría de Producto
SELECT '5.1 - Ventas por Categoria' AS prueba, p.Desc_Categoria AS categoria, SUM(f.total) AS ventas
FROM fact_detallepedido f
JOIN dim_producto p ON f.sk_producto = p.sk_producto
GROUP BY p.Desc_Categoria
ORDER BY ventas DESC;

-- Agregación 2: Ventas por Mes y Año
SELECT '5.1 - Ventas por Mes' AS prueba, t.anio, t.nombre_mes, SUM(f.total) AS ventas_mes
FROM fact_detallepedido f
JOIN dim_tiempo t ON f.sk_fecha_pedido = t.sk_tiempo
GROUP BY t.anio, t.nombre_mes, t.mes
ORDER BY t.anio, t.mes;

-- Agregación 3: Ventas por País del Cliente
SELECT '5.1 - Ventas por Pais' AS prueba, c.pais, SUM(f.total) AS ventas
FROM fact_detallepedido f
JOIN dim_cliente c ON f.sk_cliente = c.sk_cliente
GROUP BY c.pais
ORDER BY ventas DESC;

-- Agregación 4: Ventas por Proveedor
SELECT '5.1 - Ventas por Proveedor' AS prueba, p.proveedor, SUM(f.total) AS ventas
FROM fact_detallepedido f
JOIN dim_producto p ON f.sk_producto = p.sk_producto
GROUP BY p.proveedor
ORDER BY ventas DESC;

