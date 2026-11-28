
-- SCRIPT 3 - CARGA AL DATA MART ESTRELLA 

CREATE DATABASE IF NOT EXISTS dw_estrella_jardineria;
USE dw_estrella_jardineria;

DROP TABLE IF EXISTS fact_DetallePedido;
DROP TABLE IF EXISTS dim_producto;
DROP TABLE IF EXISTS dim_cliente;
DROP TABLE IF EXISTS dim_tiempo;

-- PASO 1 - DIM_TIEMPO
-- Rango: 2006-01-01 a 2009-12-31, años completos a proposito.

CREATE TABLE dim_tiempo (
  sk_tiempo INT PRIMARY KEY,
  fecha DATE NOT NULL,
  anio SMALLINT,
  mes TINYINT,
  bimestre TINYINT,
  trimestre TINYINT,
  cuatrimestre TINYINT,
  semestre TINYINT,
  nombre_mes VARCHAR(20)
);

-- Primero vemos el rango real para confirmar
SELECT MIN(fecha_pedido) AS fecha_minima, MAX(fecha_pedido) AS fecha_maxima
FROM staging_db.stg_pedido;
SET SESSION cte_max_recursion_depth = 2000;

-- dim_tiempo de 2006-01-01 a 2009-12-31
INSERT INTO dim_tiempo (sk_tiempo, fecha, anio, mes, bimestre, trimestre, cuatrimestre, semestre, nombre_mes)
WITH RECURSIVE fechas AS (
  SELECT DATE('2006-01-01') AS fecha
  UNION ALL
  SELECT DATE_ADD(fecha, INTERVAL 1 DAY)
  FROM fechas
  WHERE fecha < DATE('2009-12-31')
)
SELECT
  CAST(DATE_FORMAT(fecha, '%Y%m%d') AS UNSIGNED) AS sk_tiempo,
  fecha,
  YEAR(fecha) AS anio,
  MONTH(fecha) AS mes,
  CEIL(MONTH(fecha) / 2) AS bimestre,
  QUARTER(fecha) AS trimestre,
  CEIL(MONTH(fecha) / 4) AS cuatrimestre,
  CEIL(MONTH(fecha) / 6) AS semestre,
  MONTHNAME(fecha) AS nombre_mes
FROM fechas;

-- Verificacion: tiene que dar 1461 dias, 4 anios completos
SELECT COUNT(*) AS total_dim_tiempo, MIN(fecha) AS desde, MAX(fecha) AS hasta
FROM dim_tiempo;

-- PASO 2 - DIM_CLIENTE

CREATE TABLE dim_cliente (
  sk_cliente INT AUTO_INCREMENT PRIMARY KEY,
  id_cliente VARCHAR(64),
  nombre_cliente VARCHAR(64),
  ciudad VARCHAR(100),
  region VARCHAR(100),
  pais VARCHAR(100)
);

INSERT INTO dim_cliente (id_cliente, nombre_cliente, ciudad, region, pais)
SELECT
  ID_cliente_hash AS id_cliente,
  COALESCE(NULLIF(UPPER(TRIM(nombre_cliente_hash)), ''), 'Desconocido') AS nombre_cliente,
  COALESCE(NULLIF(UPPER(TRIM(ciudad)), ''), 'Desconocido') AS ciudad,
  COALESCE(NULLIF(UPPER(TRIM(region)), ''), 'Desconocido') AS region,
  COALESCE(NULLIF(UPPER(TRIM(pais)), ''), 'Desconocido') AS pais
FROM (
  -- Seguro: si vuelve a aparecer el duplicado de Lasas, solo pasa 1
  SELECT *, ROW_NUMBER() OVER (PARTITION BY nombre_cliente_hash, telefono_hash ORDER BY fecha_carga DESC) AS rn
  FROM staging_db.stg_cliente
) c
WHERE rn = 1;

-- Verificacion: tiene que dar 35
SELECT COUNT(*) AS total_dim_cliente FROM dim_cliente;

-- PASO 3 - DIM_PRODUCTO

CREATE TABLE dim_producto (
  sk_producto INT AUTO_INCREMENT PRIMARY KEY,
  ID_producto INT,
  CodigoProducto VARCHAR(15),
  nombre VARCHAR(100),
  Id_Categoria INT,
  Desc_Categoria VARCHAR(100),
  dimensiones VARCHAR(50),
  proveedor VARCHAR(100)
);

TRUNCATE TABLE dim_producto;
INSERT INTO dim_producto (ID_producto, CodigoProducto, nombre, Id_Categoria, Desc_Categoria, dimensiones, proveedor)
SELECT
  p.ID_producto,
  COALESCE(NULLIF(UPPER(TRIM(p.CodigoProducto)), ''), 'Desconocido') AS CodigoProducto,
  COALESCE(NULLIF(UPPER(TRIM(p.nombre)), ''), 'Desconocido') AS nombre,
  p.Categoria AS Id_Categoria,
  COALESCE(NULLIF(UPPER(TRIM(c.Desc_Categoria)), ''), 'Desconocido') AS Desc_Categoria,
  COALESCE(NULLIF(UPPER(TRIM(p.dimensiones)), ''), 'Desconocido') AS dimensiones,
  COALESCE(NULLIF(UPPER(TRIM(p.proveedor)), ''), 'Desconocido') AS proveedor
FROM staging_db.stg_producto p

JOIN staging_db.stg_categoria_producto c ON p.Categoria = c.Id_Categoria;
-- verificación de los 276 registros
SELECT COUNT(*) AS total_dim_producto FROM dim_producto;

-- Se muestran todas las categorías.
SELECT Id_Categoria, Desc_Categoria, COUNT(*) AS cuantos
FROM dim_producto
GROUP BY Id_Categoria, Desc_Categoria;

-- PASO 4 - FACT_DETALLEPEDIDO (Tabla de Hechos)

CREATE TABLE fact_DetallePedido (
  id_fact_detalle_pedido INT AUTO_INCREMENT PRIMARY KEY,
  sk_producto INT,
  sk_cliente INT,
  sk_fecha_pedido INT,
  sk_fecha_esperada INT,
  sk_fecha_entrega INT,
  id_pedido INT, -- Dimension degenerada
  id_detalle_pedido INT, -- Dimension degenerada
  estado VARCHAR(15), -- Dimension degenerada
  cantidad INT,
  precio_unidad DECIMAL(15,2),
  total DECIMAL(15,2),
  dias_entrega INT, -- NULL si la fecha esta mal, nunca negativo, nunca inventado
  dias_espera INT, -- Igual para fecha_esperada
  FOREIGN KEY (sk_producto) REFERENCES dim_producto(sk_producto),
  FOREIGN KEY (sk_cliente) REFERENCES dim_cliente(sk_cliente),
  FOREIGN KEY (sk_fecha_pedido) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_fecha_esperada) REFERENCES dim_tiempo(sk_tiempo),
  FOREIGN KEY (sk_fecha_entrega) REFERENCES dim_tiempo(sk_tiempo)
);


TRUNCATE TABLE fact_DetallePedido;

INSERT INTO fact_DetallePedido
(sk_producto, sk_cliente, sk_fecha_pedido, sk_fecha_esperada, sk_fecha_entrega,
 id_pedido, id_detalle_pedido, estado, cantidad, precio_unidad, total, dias_entrega, dias_espera)
SELECT
  dp.sk_producto,
  dc.sk_cliente,
  CAST(DATE_FORMAT(p.fecha_pedido, '%Y%m%d') AS UNSIGNED) AS sk_fecha_pedido,
  -- Si es NULL, queda NULL. Normal en Pendiente / Rechazado.
  CASE WHEN p.fecha_esperada IS NULL THEN NULL
       ELSE CAST(DATE_FORMAT(p.fecha_esperada, '%Y%m%d') AS UNSIGNED) END AS sk_fecha_esperada,
  -- Si es NULL, queda NULL. Normal en Pendiente.
  CASE WHEN p.fecha_entrega IS NULL THEN NULL
       ELSE CAST(DATE_FORMAT(p.fecha_entrega, '%Y%m%d') AS UNSIGNED) END AS sk_fecha_entrega,
  p.ID_pedido AS id_pedido,
  d.ID_detalle_pedido AS id_detalle_pedido,
  UPPER(TRIM(p.estado)) AS estado,
  d.cantidad,
  d.precio_unidad,
  d.cantidad * d.precio_unidad AS total,
  CASE
    WHEN p.fecha_entrega IS NULL THEN NULL
    WHEN p.fecha_entrega >= p.fecha_pedido THEN DATEDIFF(p.fecha_entrega, p.fecha_pedido)
    ELSE NULL
  END AS dias_entrega,
  CASE
    WHEN p.fecha_esperada IS NULL THEN NULL
    WHEN p.fecha_esperada >= p.fecha_pedido THEN DATEDIFF(p.fecha_esperada, p.fecha_pedido)
    ELSE NULL
  END AS dias_espera
FROM staging_db.stg_detalle_pedido d
JOIN staging_db.stg_pedido p ON d.ID_pedido = p.ID_pedido
JOIN dim_producto dp ON d.ID_producto = dp.ID_producto
JOIN dim_cliente dc ON p.ID_cliente_hash = dc.id_cliente;

