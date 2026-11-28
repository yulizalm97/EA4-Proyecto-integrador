-- 02_TRANSFORMACION
USE staging_db;
-- BLOQUE 1 - DUPLICADOS
-- Regla: Si el mismo BK aparece 2 veces, nos quedamos con el mas reciente (fecha_carga DESC)

-- PASO 1: Detectar duplicado por llave de negocio
SELECT nombre_cliente_hash, telefono_hash, ciudad, region, pais,
       COUNT(*) AS veces,
       GROUP_CONCAT(ID_cliente_hash) AS IDs_hash
FROM staging_db.stg_cliente
GROUP BY nombre_cliente_hash, telefono_hash, ciudad, region, pais
HAVING COUNT(*) > 1;

-- PASO 2: Ver los 2 registros completos para decidir cuál dejar
SELECT ID_cliente_hash, fecha_carga, limite_credito, ID_empleado_rep_ventas,
       ciudad, region, pais
FROM staging_db.stg_cliente
WHERE nombre_cliente_hash = '5cf82b0bff2d48f601f83197e30f651517ca6a866a6525b74a36978ea8fe73b8'
ORDER BY fecha_carga DESC;

DELETE FROM staging_db.stg_cliente
WHERE ID_cliente_hash = '4fc82b26aecb47d2868c4efbe3581732a3e7cbcc6c2efb32062c08170a05eeb8';

-- PASO 4: Verificar que quedó en 35 porque antes estaba en 36.
SELECT COUNT(*) AS total_staging_limpio
FROM staging_db.stg_cliente;

SELECT nombre_cliente_hash, telefono_hash, COUNT(*) AS veces
FROM staging_db.stg_cliente
GROUP BY nombre_cliente_hash, telefono_hash
HAVING COUNT(*) > 1;

-- Duplicado REAL: mismo nombre + misma dimensión + mismo proveedor + mismo precio
SELECT nombre, dimensiones, proveedor, precio_venta, COUNT(*) AS veces
FROM staging_db.stg_producto
GROUP BY nombre, dimensiones, proveedor, precio_venta
HAVING COUNT(*) > 1;

SELECT
  SUM(CASE WHEN nombre IS NULL THEN 1 ELSE 0 END) AS nombre_nulo,
  SUM(CASE WHEN dimensiones IS NULL THEN 1 ELSE 0 END) AS dimensiones_nulo,
  SUM(CASE WHEN precio_venta IS NULL THEN 1 ELSE 0 END) AS precio_nulo,
  COUNT(*) AS total
FROM staging_db.stg_producto;

-- Paso 1: ¿Cuántos pedidos y cuántos estados hay?
SELECT estado, COUNT(*) AS cantidad
FROM staging_db.stg_pedido
GROUP BY estado
ORDER BY cantidad DESC;

-- Paso 2: ¿Hay pedidos con fechas ilógicas o nulos?
SELECT
  COUNT(*) AS total,
  SUM(CASE WHEN ID_cliente_hash IS NULL THEN 1 ELSE 0 END) AS cliente_nulo,
  SUM(CASE WHEN fecha_pedido IS NULL THEN 1 ELSE 0 END) AS fecha_pedido_nulo,
  SUM(CASE WHEN fecha_entrega < fecha_pedido THEN 1 ELSE 0 END) AS entrega_antes_de_pedido,
  SUM(CASE WHEN fecha_esperada < fecha_pedido THEN 1 ELSE 0 END) AS esperada_antes_de_pedido
FROM staging_db.stg_pedido;

SELECT ID_pedido, ID_cliente_hash, estado,
       fecha_pedido, fecha_esperada, fecha_entrega
FROM staging_db.stg_pedido
WHERE fecha_entrega < fecha_pedido
   OR fecha_esperada < fecha_pedido
ORDER BY fecha_pedido;

SELECT
  COUNT(*) AS total_detalle,
  SUM(CASE WHEN ID_pedido IS NULL THEN 1 ELSE 0 END) AS pedido_nulo,
  SUM(CASE WHEN ID_producto IS NULL THEN 1 ELSE 0 END) AS producto_nulo,
  SUM(CASE WHEN cantidad <= 0 THEN 1 ELSE 0 END) AS cantidad_cero_o_negativa,
  SUM(CASE WHEN precio_unidad <= 0 THEN 1 ELSE 0 END) AS precio_cero_o_negativo
FROM staging_db.stg_detalle_pedido;

-- Detalle huérfano: que no tenga pedido o producto en sus tablas
SELECT
  (SELECT COUNT(*) FROM staging_db.stg_detalle_pedido d
   LEFT JOIN staging_db.stg_pedido p ON d.ID_pedido = p.ID_pedido
   WHERE p.ID_pedido IS NULL) AS detalle_sin_pedido,
  (SELECT COUNT(*) FROM staging_db.stg_detalle_pedido d
   LEFT JOIN staging_db.stg_producto pr ON d.ID_producto = pr.ID_producto
   WHERE pr.ID_producto IS NULL) AS detalle_sin_producto;