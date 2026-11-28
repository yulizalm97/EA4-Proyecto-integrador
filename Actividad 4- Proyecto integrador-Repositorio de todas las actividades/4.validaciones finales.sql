
-- SCRIPT 4 - VALIDACION FINAL: STAGING vs DATA MART

USE dw_estrella_jardineria;

-- 1. Conteo: staging 318 detalles = hecho 318. Tiene que dar igual.
SELECT 'staging_detalle' AS origen, COUNT(*) AS total FROM staging_db.stg_detalle_pedido
UNION ALL
SELECT 'fact_detalle', COUNT(*) FROM fact_DetallePedido;

-- 2. Total de ventas: tiene que dar igual en staging y en hecho.
SELECT 'staging' AS origen, SUM(cantidad * precio_unidad) AS total_ventas
FROM staging_db.stg_detalle_pedido
UNION ALL
SELECT 'fact', SUM(total) FROM fact_DetallePedido;

-- 3. Conteo por estado: se reducen 13 pedidos que no tienen producto,no se pueden contar.
SELECT estado, COUNT(DISTINCT id_pedido) AS total_pedidos
FROM fact_DetallePedido
GROUP BY estado;

-- 4. Los 4 pedidos malos siguen ahi, en NULL, no se borraron.
SELECT id_pedido, estado, dias_entrega, dias_espera
FROM fact_DetallePedido
WHERE id_pedido IN (77, 42, 43, 44)
GROUP BY id_pedido, estado, dias_entrega, dias_espera;

-- 5. 0 huerfanos: todo detalle tiene su producto, cliente y fecha.
SELECT COUNT(*) AS huerfanos
FROM fact_DetallePedido
WHERE sk_producto IS NULL OR sk_cliente IS NULL OR sk_fecha_pedido IS NULL;
-- Tiene que dar 0