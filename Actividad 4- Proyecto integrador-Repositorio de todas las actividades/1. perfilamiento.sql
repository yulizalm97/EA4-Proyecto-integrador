-- 01_PERFILAMIENTO.SQL
USE staging_db;

-- Conteo total
SELECT '1.1 Conteo stg_pedido' AS chequeo, COUNT(*) AS total FROM staging_db.stg_pedido;

-- Nulos por columna: ID nunca puede ser NULL, fecha_entrega si puede ser NULL si aun no se entrega
SELECT '1.2 Nulos stg_pedido' AS chequeo,
  SUM(CASE WHEN ID_pedido IS NULL THEN 1 ELSE 0 END) AS nulos_ID_pedido,
  SUM(CASE WHEN ID_cliente_hash IS NULL THEN 1 ELSE 0 END) AS nulos_ID_cliente,
  SUM(CASE WHEN fecha_pedido IS NULL THEN 1 ELSE 0 END) AS nulos_fecha_pedido,
  SUM(CASE WHEN fecha_entrega IS NULL THEN 1 ELSE 0 END) AS nulos_fecha_entrega,
  SUM(CASE WHEN estado IS NULL OR TRIM(estado) = '' THEN 1 ELSE 0 END) AS vacios_estado
FROM staging_db.stg_pedido;

-- Valores distintos en estado: aqui se ve si el mismo estado esta escrito mal varias veces

SELECT '1.3 Distintos estado' AS chequeo, estado, COUNT(*) AS veces
FROM staging_db.stg_pedido GROUP BY estado ORDER BY estado;

-- PRECISION: Fecha invertida. Un pedido no puede entregarse antes de pedirse.
SELECT '1.4 Fecha invertida' AS chequeo, ID_pedido, fecha_pedido, fecha_entrega, estado
FROM staging_db.stg_pedido WHERE fecha_pedido > fecha_entrega;

-- Fechas fuera de rango
SELECT '1.5 Fecha fuera de rango' AS chequeo, ID_pedido, fecha_pedido, fecha_entrega
FROM staging_db.stg_pedido WHERE fecha_pedido < '2000-01-01' OR fecha_pedido > CURDATE();

-- COHERENCIA: Estado Entregado pero sin fecha_entrega. Si dice Entregado, tiene que tener fecha.
SELECT '1.6 Entregado sin fecha' AS chequeo, ID_pedido, estado, fecha_entrega
FROM staging_db.stg_pedido
WHERE UPPER(TRIM(estado)) = 'ENTREGADO' AND (fecha_entrega IS NULL OR TRIM(fecha_entrega) = '');

-- Caracteres rotos 3b
SELECT '1.7 Caracteres rotos pedido' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_pedido
WHERE estado LIKE '%?%' OR estado LIKE '%[STRIPPED 3 bytes]%' OR estado LIKE '%Ã%';

-- UNICIDAD: Duplicados por ID_pedido
SELECT '1.8 Duplicados pedido' AS chequeo, ID_pedido, COUNT(*) AS veces
FROM staging_db.stg_pedido GROUP BY ID_pedido HAVING COUNT(*) > 1;

-- Huerfanos: pedidos que apuntan a un cliente que no existe. Si da mas de 0, esas ventas van a desaparecer.
SELECT '1.9 Huerfanos pedido-cliente' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_pedido pe
LEFT JOIN staging_db.stg_cliente c ON pe.ID_cliente_hash = c.ID_cliente_hash
WHERE c.ID_cliente_hash IS NULL;


-- stg_cliente

SELECT '2.1 Conteo stg_cliente' AS chequeo, COUNT(*) AS total FROM staging_db.stg_cliente;

SELECT '2.2 Nulos cliente' AS chequeo,
  SUM(CASE WHEN ID_cliente_hash IS NULL THEN 1 ELSE 0 END) AS nulos_ID,
  SUM(CASE WHEN nombre_cliente_hash IS NULL OR TRIM(nombre_cliente_hash) = '' THEN 1 ELSE 0 END) AS vacios_nombre,
  SUM(CASE WHEN ciudad IS NULL OR TRIM(ciudad) = '' THEN 1 ELSE 0 END) AS vacios_ciudad,
  SUM(CASE WHEN pais IS NULL OR TRIM(pais) = '' THEN 1 ELSE 0 END) AS vacios_pais
FROM staging_db.stg_cliente;

-- Mismo nombre escrito mal: Bogota, BOGOTA, Bogota con espacio, Bogotá
SELECT '2.3 Distintos ciudad' AS chequeo, ciudad, COUNT(*) AS veces
FROM staging_db.stg_cliente GROUP BY ciudad ORDER BY ciudad;

SELECT '2.4 Distintos pais' AS chequeo, pais, COUNT(*) AS veces
FROM staging_db.stg_cliente GROUP BY pais ORDER BY pais;

-- UNICIDAD: Novedad reportada, un cliente repetido por ID
SELECT '2.5 Duplicados cliente por ID' AS chequeo, ID_cliente_hash, COUNT(*) AS veces
FROM staging_db.stg_cliente GROUP BY ID_cliente_hash HAVING COUNT(*) > 1;

-- Duplicados escondidos: mismo nombre + mismo telefono, aunque el ID sea diferente
SELECT '2.6 Duplicados cliente por nombre+telefono' AS chequeo, nombre_cliente_hash, telefono_hash, COUNT(*) AS veces
FROM staging_db.stg_cliente GROUP BY nombre_cliente_hash, telefono_hash HAVING COUNT(*) > 1;

-- VALIDEZ: datos ficticios o de poca credibilidad. 
SELECT '2.7 Clientes sospechosos' AS chequeo, ID_cliente_hash, nombre_cliente_hash, ciudad, pais
FROM staging_db.stg_cliente
WHERE ciudad LIKE '%test%' OR ciudad LIKE '%xxx%' OR ciudad LIKE '%123%' OR pais LIKE '%test%';

-- Caracteres rotos: nombre_cliente_hash esta hasheado, importan ciudad, region, pais.
SELECT '2.8 Caracteres rotos cliente' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_cliente
WHERE ciudad LIKE '%?%' OR ciudad LIKE '%[STRIPPED 3 bytes]%' OR ciudad LIKE '%Ã%'
   OR pais LIKE '%?%' OR pais LIKE '%[STRIPPED 3 bytes]%' OR pais LIKE '%Ã%';

--  stg_producto

SELECT '3.1 Conteo producto' AS chequeo, COUNT(*) AS total FROM staging_db.stg_producto;

SELECT '3.2 Nulos producto' AS chequeo,
  SUM(CASE WHEN ID_producto IS NULL THEN 1 ELSE 0 END) AS nulos_ID,
  SUM(CASE WHEN nombre IS NULL OR TRIM(nombre) = '' THEN 1 ELSE 0 END) AS vacios_nombre,
  SUM(CASE WHEN Categoria IS NULL OR TRIM(Categoria) = '' THEN 1 ELSE 0 END) AS vacios_categoria
FROM staging_db.stg_producto;

SELECT '3.3 Distintos Categoria' AS chequeo, Categoria, COUNT(*) AS veces
FROM staging_db.stg_producto GROUP BY Categoria ORDER BY Categoria;

SELECT '3.4 Precio o stock invalido' AS chequeo, ID_producto, nombre, cantidad_stock, precio_venta
FROM staging_db.stg_producto
WHERE CAST(cantidad_stock AS DECIMAL(15,2)) < 0 OR CAST(precio_venta AS DECIMAL(15,2)) <= 0;

SELECT '3.5 Duplicados producto' AS chequeo, ID_producto, COUNT(*) AS veces
FROM staging_db.stg_producto GROUP BY ID_producto HAVING COUNT(*) > 1;

-- Caracteres rotos:  por tildes y enie.
SELECT '3.6 Caracteres rotos producto' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_producto
WHERE nombre LIKE '%?%' OR nombre LIKE '%[STRIPPED 3 bytes]%' OR nombre LIKE '%Ã%'
   OR Categoria LIKE '%?%' OR Categoria LIKE '%[STRIPPED 3 bytes]%' OR Categoria LIKE '%Ã%';

-- stg_detalle_pedido

SELECT '4.1 Conteo detalle' AS chequeo, COUNT(*) AS total FROM staging_db.stg_detalle_pedido;

SELECT '4.2 Nulos detalle' AS chequeo,
  SUM(CASE WHEN ID_detalle_pedido IS NULL THEN 1 ELSE 0 END) AS nulos_ID_detalle,
  SUM(CASE WHEN ID_pedido IS NULL THEN 1 ELSE 0 END) AS nulos_ID_pedido,
  SUM(CASE WHEN ID_producto IS NULL THEN 1 ELSE 0 END) AS nulos_ID_producto
FROM staging_db.stg_detalle_pedido;

-- Cantidad o precio en 0 o negativo
SELECT '4.3 Cantidad o precio invalido' AS chequeo, ID_detalle_pedido, ID_pedido, ID_producto, cantidad, precio_unidad
FROM staging_db.stg_detalle_pedido
WHERE CAST(cantidad AS DECIMAL(15,2)) <= 0 OR CAST(precio_unidad AS DECIMAL(15,2)) <= 0;

-- UNICIDAD: Granularidad 1 fila = 1 linea de 1 pedido.
SELECT '4.4 Duplicados detalle' AS chequeo, ID_detalle_pedido, COUNT(*) AS veces
FROM staging_db.stg_detalle_pedido GROUP BY ID_detalle_pedido HAVING COUNT(*) > 1;

-- Huerfanos detalle-pedido y detalle-producto
SELECT '4.5 Huerfanos detalle-pedido' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_detalle_pedido d
LEFT JOIN staging_db.stg_pedido p ON d.ID_pedido = p.ID_pedido WHERE p.ID_pedido IS NULL;

SELECT '4.6 Huerfanos detalle-producto' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_detalle_pedido d
LEFT JOIN staging_db.stg_producto pr ON d.ID_producto = pr.ID_producto WHERE pr.ID_producto IS NULL;

-- Suma de control: debe ser igual en origen y staging
SELECT '4.7 Suma control detalle' AS chequeo,
  (SELECT SUM(CAST(cantidad AS DECIMAL(15,2)) * CAST(precio_unidad AS DECIMAL(15,2))) FROM tienda_jardineria.detalle_pedido) AS suma_origen,
  (SELECT SUM(CAST(cantidad AS DECIMAL(15,2)) * CAST(precio_unidad AS DECIMAL(15,2))) FROM staging_db.stg_detalle_pedido) AS suma_staging;


-- stg_categoria_producto

SELECT '5.1 Conteo categoria' AS chequeo, COUNT(*) AS total FROM staging_db.stg_categoria_producto;

SELECT '5.2 Nulos categoria' AS chequeo,
  SUM(CASE WHEN id_Categoria IS NULL THEN 1 ELSE 0 END) AS nulos_ID,
  SUM(CASE WHEN Desc_Categoria IS NULL OR TRIM(Desc_Categoria) = '' THEN 1 ELSE 0 END) AS vacios_descripcion
FROM staging_db.stg_categoria_producto;

SELECT '5.3 Distintos Desc_Categoria' AS chequeo, Desc_Categoria, COUNT(*) AS veces
FROM staging_db.stg_categoria_producto GROUP BY Desc_Categoria ORDER BY Desc_Categoria;

SELECT '5.4 Duplicados categoria' AS chequeo, id_Categoria, COUNT(*) AS veces
FROM staging_db.stg_categoria_producto GROUP BY id_Categoria HAVING COUNT(*) > 1;

SELECT '5.5 Caracteres rotos categoria' AS chequeo, COUNT(*) AS cantidad
FROM staging_db.stg_categoria_producto
WHERE Desc_Categoria LIKE '%?%' OR Desc_Categoria LIKE '%[STRIPPED 3 bytes]%' OR Desc_Categoria LIKE '%Ã%';

SELECT 
  estado,
  LENGTH(estado) AS largo,
  COUNT(*) AS veces
FROM staging_db.stg_pedido
GROUP BY estado, LENGTH(estado)
ORDER BY estado;