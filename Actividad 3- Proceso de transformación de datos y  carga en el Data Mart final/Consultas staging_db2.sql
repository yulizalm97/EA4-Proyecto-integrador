CREATE OR REPLACE VIEW staging_db.vw_validacion_consistencia AS

-- 1. CONTEO
SELECT '1. Conteo' AS validacion, 'pedido' AS tabla,
  (SELECT COUNT(*) FROM tienda_jardineria.pedido) AS valor_origen,
  (SELECT COUNT(*) FROM staging_db.stg_pedido) AS valor_staging,
  IF((SELECT COUNT(*) FROM tienda_jardineria.pedido) = (SELECT COUNT(*) FROM staging_db.stg_pedido), 'OK', 'FALLO') AS estado
UNION ALL
SELECT '1. Conteo', 'cliente',
  (SELECT COUNT(*) FROM tienda_jardineria.cliente),
  (SELECT COUNT(*) FROM staging_db.stg_cliente),
  IF((SELECT COUNT(*) FROM tienda_jardineria.cliente) = (SELECT COUNT(*) FROM staging_db.stg_cliente), 'OK', 'FALLO')
UNION ALL
SELECT '1. Conteo', 'producto',
  (SELECT COUNT(*) FROM tienda_jardineria.producto),
  (SELECT COUNT(*) FROM staging_db.stg_producto),
  IF((SELECT COUNT(*) FROM tienda_jardineria.producto) = (SELECT COUNT(*) FROM staging_db.stg_producto), 'OK', 'FALLO')
UNION ALL
SELECT '1. Conteo', 'detalle_pedido',
  (SELECT COUNT(*) FROM tienda_jardineria.detalle_pedido),
  (SELECT COUNT(*) FROM staging_db.stg_detalle_pedido),
  IF((SELECT COUNT(*) FROM tienda_jardineria.detalle_pedido) = (SELECT COUNT(*) FROM staging_db.stg_detalle_pedido), 'OK', 'FALLO')
UNION ALL
SELECT '1. Conteo', 'categoria_producto',
  (SELECT COUNT(*) FROM tienda_jardineria.categoria_producto),
  (SELECT COUNT(*) FROM staging_db.stg_categoria_producto),
  IF((SELECT COUNT(*) FROM tienda_jardineria.categoria_producto) = (SELECT COUNT(*) FROM staging_db.stg_categoria_producto), 'OK', 'FALLO')

UNION ALL
-- 2. SUMA DE CONTROL - esta es la que sí tienes: cantidad * precio_unidad
SELECT '2. Suma control', 'detalle_pedido',
  (SELECT SUM(cantidad * precio_unidad) FROM tienda_jardineria.detalle_pedido),
  (SELECT SUM(cantidad * precio_unidad) FROM staging_db.stg_detalle_pedido),
  IF((SELECT SUM(cantidad * precio_unidad) FROM tienda_jardineria.detalle_pedido) = (SELECT SUM(cantidad * precio_unidad) FROM staging_db.stg_detalle_pedido), 'OK', 'FALLO')

UNION ALL
-- 3. NULOS EN CLAVES
SELECT '3. Nulos en clave', 'pedido',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_pedido WHERE ID_pedido IS NULL),
  IF((SELECT COUNT(*) FROM staging_db.stg_pedido WHERE ID_pedido IS NULL) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '3. Nulos en clave', 'detalle_pedido',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_detalle_pedido WHERE ID_detalle_pedido IS NULL OR ID_pedido IS NULL OR ID_producto IS NULL),
  IF((SELECT COUNT(*) FROM staging_db.stg_detalle_pedido WHERE ID_detalle_pedido IS NULL OR ID_pedido IS NULL OR ID_producto IS NULL) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '3. Nulos en clave', 'cliente',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_cliente WHERE ID_cliente_hash IS NULL),
  IF((SELECT COUNT(*) FROM staging_db.stg_cliente WHERE ID_cliente_hash IS NULL) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '3. Nulos en clave', 'producto',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_producto WHERE ID_producto IS NULL),
  IF((SELECT COUNT(*) FROM staging_db.stg_producto WHERE ID_producto IS NULL) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '3. Nulos en clave', 'categoria_producto',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_categoria_producto WHERE id_Categoria IS NULL),
  IF((SELECT COUNT(*) FROM staging_db.stg_categoria_producto WHERE id_Categoria IS NULL) = 0, 'OK', 'FALLO')

UNION ALL
-- 3b. CARACTERES ROTOS - en tus campos de texto
-- ¿Por qué 3b y no 4? Porque no es una validación nueva, es la parte B de la 3.
-- La 3 revisa calidad por NULOS, la 3b revisa calidad por CARACTERES DAÑADOS.
-- Se deja como 3b para que Duplicados siga siendo 4 y no se descuadre tu informe.
SELECT '3b. Caracteres rotos', 'producto',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_producto WHERE nombre LIKE '%?%' OR nombre LIKE '%[STRIPPED 3 bytes]%'),
  IF((SELECT COUNT(*) FROM staging_db.stg_producto WHERE nombre LIKE '%?%' OR nombre LIKE '%[STRIPPED 3 bytes]%') = 0, 'OK', 'FALLO')
UNION ALL
SELECT '3b. Caracteres rotos', 'categoria_producto',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_categoria_producto WHERE Desc_Categoria LIKE '%?%' OR Desc_Categoria LIKE '%[STRIPPED 3 bytes]%'),
  IF((SELECT COUNT(*) FROM staging_db.stg_categoria_producto WHERE Desc_Categoria LIKE '%?%' OR Desc_Categoria LIKE '%[STRIPPED 3 bytes]%') = 0, 'OK', 'FALLO')
UNION ALL
-- CORREGIDO SEGÚN TU FOTO: stg_pedido NO tiene comentarios, solo tiene estado
SELECT '3b. Caracteres rotos', 'pedido',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_pedido WHERE estado LIKE '%?%' OR estado LIKE '%[STRIPPED 3 bytes]%'),
  IF((SELECT COUNT(*) FROM staging_db.stg_pedido WHERE estado LIKE '%?%' OR estado LIKE '%[STRIPPED 3 bytes]%') = 0, 'OK', 'FALLO')
UNION ALL
-- CORREGIDO SEGÚN TU FOTO: stg_cliente NO tiene nombre_cliente, tiene nombre_cliente_hash
SELECT '3b. Caracteres rotos', 'cliente',
  0,
  (SELECT COUNT(*) FROM staging_db.stg_cliente WHERE nombre_cliente_hash LIKE '%?%' OR nombre_cliente_hash LIKE '%[STRIPPED 3 bytes]%'),
  IF((SELECT COUNT(*) FROM staging_db.stg_cliente WHERE nombre_cliente_hash LIKE '%?%' OR nombre_cliente_hash LIKE '%[STRIPPED 3 bytes]%') = 0, 'OK', 'FALLO')

UNION ALL
-- 4. CLAVES ÚNICAS / DUPLICADOS
SELECT '4. Duplicados', 'pedido',
  0,
  (SELECT COUNT(*) FROM (SELECT ID_pedido FROM staging_db.stg_pedido GROUP BY ID_pedido HAVING COUNT(*) > 1) AS d),
  IF((SELECT COUNT(*) FROM (SELECT ID_pedido FROM staging_db.stg_pedido GROUP BY ID_pedido HAVING COUNT(*) > 1) AS d) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '4. Duplicados', 'producto',
  0,
  (SELECT COUNT(*) FROM (SELECT ID_producto FROM staging_db.stg_producto GROUP BY ID_producto HAVING COUNT(*) > 1) AS d),
  IF((SELECT COUNT(*) FROM (SELECT ID_producto FROM staging_db.stg_producto GROUP BY ID_producto HAVING COUNT(*) > 1) AS d) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '4. Duplicados', 'cliente',
  0,
  (SELECT COUNT(*) FROM (SELECT ID_cliente_hash FROM staging_db.stg_cliente GROUP BY ID_cliente_hash HAVING COUNT(*) > 1) AS d),
  IF((SELECT COUNT(*) FROM (SELECT ID_cliente_hash FROM staging_db.stg_cliente GROUP BY ID_cliente_hash HAVING COUNT(*) > 1) AS d) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '4. Duplicados', 'detalle_pedido',
  0,
  (SELECT COUNT(*) FROM (SELECT ID_detalle_pedido FROM staging_db.stg_detalle_pedido GROUP BY ID_detalle_pedido HAVING COUNT(*) > 1) AS d),
  IF((SELECT COUNT(*) FROM (SELECT ID_detalle_pedido FROM staging_db.stg_detalle_pedido GROUP BY ID_detalle_pedido HAVING COUNT(*) > 1) AS d) = 0, 'OK', 'FALLO')
UNION ALL
SELECT '4. Duplicados', 'categoria_producto',
  0,
  (SELECT COUNT(*) FROM (SELECT id_Categoria FROM staging_db.stg_categoria_producto GROUP BY id_Categoria HAVING COUNT(*) > 1) AS d),
  IF((SELECT COUNT(*) FROM (SELECT id_Categoria FROM staging_db.stg_categoria_producto GROUP BY id_Categoria HAVING COUNT(*) > 1) AS d) = 0, 'OK', 'FALLO');


  -- Figura 13. Tabla de validación de formato tipo de datos tienda_jardineria
DESCRIBE tienda_jardineria.detalle_pedido;

-- Figura 14. Tabla de validación de formato tipo de datos staging_db
DESCRIBE staging_db.stg_detalle_pedido;