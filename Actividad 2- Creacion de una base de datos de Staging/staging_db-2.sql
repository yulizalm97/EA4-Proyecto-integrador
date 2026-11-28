-- 1. Crear la base de datos aparte para Staging (Regla 1)
CREATE DATABASE IF NOT EXISTS staging_db;
USE staging_db;

-- Tabla: stg_categoria_producto
DROP TABLE IF EXISTS stg_categoria_producto;
CREATE TABLE stg_categoria_producto (
    Id_Categoria VARCHAR(50),
    Desc_Categoria VARCHAR(100),
    -- Columnas de Control (Regla 5)
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fuente_origen VARCHAR(100) DEFAULT 'tienda_jardineria'
);

-- Tabla: stg_cliente (Con Seudonimización / Habeas Data)
DROP TABLE IF EXISTS stg_cliente;
CREATE TABLE stg_cliente (
    ID_cliente_hash VARCHAR(64),      -- Cédula / ID seudonimizado con SHA256
    nombre_cliente_hash VARCHAR(64),  -- Nombre encriptado para Habeas Data
    telefono_hash VARCHAR(64),        -- Teléfono encriptado
    ciudad VARCHAR(100),
    region VARCHAR(100),
    pais VARCHAR(100),
    ID_empleado_rep_ventas VARCHAR(50),
    limite_credito VARCHAR(50),
    -- Columnas de Control (Regla 5)
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fuente_origen VARCHAR(100) DEFAULT 'tienda_jardineria'
);

-- Tabla: stg_producto
DROP TABLE IF EXISTS stg_producto;
CREATE TABLE stg_producto (
    ID_producto VARCHAR(50),
    CodigoProducto VARCHAR(50),
    nombre VARCHAR(150),
    Categoria VARCHAR(50),
    dimensiones VARCHAR(50),
    proveedor VARCHAR(100),
    cantidad_en_stock VARCHAR(50),
    precio_venta VARCHAR(50),
    precio_proveedor VARCHAR(50),
    -- Columnas de Control (Regla 5)
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fuente_origen VARCHAR(100) DEFAULT 'tienda_jardineria'
);


-- Tabla: stg_pedido
DROP TABLE IF EXISTS stg_pedido;
CREATE TABLE stg_pedido (
    ID_pedido VARCHAR(50),
    fecha_pedido VARCHAR(50),
    fecha_esperada VARCHAR(50),
    fecha_entrega VARCHAR(50),
    estado VARCHAR(50),
    ID_cliente_hash VARCHAR(64),      -- Llave lógica enmascarada sin FK física (Regla 4)
    -- Columnas de Control (Regla 5)
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fuente_origen VARCHAR(100) DEFAULT 'tienda_jardineria'
);

-- Tabla: stg_detalle_pedido
DROP TABLE IF EXISTS stg_detalle_pedido;
CREATE TABLE stg_detalle_pedido (
    ID_detalle_pedido VARCHAR(50),
    ID_pedido VARCHAR(50),
    ID_producto VARCHAR(50),
    cantidad VARCHAR(50),
    precio_unidad VARCHAR(50),
    numero_linea VARCHAR(50),
    -- Columnas de Control (Regla 5)
    fecha_carga TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fuente_origen VARCHAR(100) DEFAULT 'tienda_jardineria'
);

-- 1. CARGA COMPLETA DE CATEGORIA PRODUCTO
TRUNCATE TABLE stg_categoria_producto;

INSERT INTO stg_categoria_producto (
    Id_Categoria, 
    Desc_Categoria
)
SELECT 
    c.Id_Categoria, 
    c.Desc_Categoria
FROM tienda_jardineria.categoria_producto c;

-- 2. CARGA COMPLETA DE CLIENTE (CON SEUDONIMIZACIÓN HABEAS DATA)
TRUNCATE TABLE stg_cliente;

INSERT INTO stg_cliente (
    ID_cliente_hash, 
    nombre_cliente_hash, 
    telefono_hash, 
    ciudad, 
    region, 
    pais, 
    ID_empleado_rep_ventas, 
    limite_credito
)
SELECT 
    -- Aplicación de SHA256 para cumplir la Ley 1581 (Habeas Data Colombia)
    SHA2(CAST(cl.ID_cliente AS CHAR), 256) AS ID_cliente_hash,
    SHA2(cl.nombre_cliente, 256) AS nombre_cliente_hash,
    SHA2(cl.telefono, 256) AS telefono_hash,
    cl.ciudad,
    cl.region,
    cl.pais,
    cl.ID_empleado_rep_ventas,
    cl.limite_credito
FROM tienda_jardineria.cliente cl;

-- 3. CARGA COMPLETA DE PRODUCTO
TRUNCATE TABLE stg_producto;

INSERT INTO stg_producto (
    ID_producto, 
    CodigoProducto, 
    nombre, 
    Categoria, 
    dimensiones, 
    proveedor, 
    cantidad_en_stock, 
    precio_venta, 
    precio_proveedor
)
SELECT 
    p.ID_producto,
    p.CodigoProducto,
    p.nombre,
    p.Categoria,
    p.dimensiones,
    p.proveedor,
    p.cantidad_en_stock,
    p.precio_venta,
    p.precio_proveedor
FROM tienda_jardineria.producto p;

-- 4. CARGA COMPLETA DE PEDIDO
TRUNCATE TABLE stg_pedido;

INSERT INTO stg_pedido (
    ID_pedido, 
    fecha_pedido, 
    fecha_esperada, 
    fecha_entrega, 
    estado, 
    ID_cliente_hash
)
SELECT 
    pe.ID_pedido,
    pe.fecha_pedido,
    pe.fecha_esperada,
    pe.fecha_entrega,
    pe.estado,
    -- Hasheamos la FK con el mismo algoritmo para mantener la unibilidad relacional
    SHA2(CAST(pe.ID_cliente AS CHAR), 256) AS ID_cliente_hash
FROM tienda_jardineria.pedido pe;

-- 5. CARGA COMPLETA DE DETALLE PEDIDO
TRUNCATE TABLE stg_detalle_pedido;

INSERT INTO stg_detalle_pedido (
    ID_detalle_pedido, 
    ID_pedido, 
    ID_producto, 
    cantidad, 
    precio_unidad, 
    numero_linea
)
SELECT 
    dp.ID_detalle_pedido,
    dp.ID_pedido,
    dp.ID_producto,
    dp.cantidad,
    dp.precio_unidad,
    dp.numero_linea
FROM tienda_jardineria.detalle_pedido dp;

-- perfilado de comprobación --
-- 1. CONCILIACIÓN DE VOLUMEN (Garantizar que no se perdieron filas)
SELECT 'stg_categoria_producto' AS tabla, COUNT(*) AS filas_staging, (SELECT COUNT(*) FROM tienda_jardineria.categoria_producto) AS filas_origen FROM stg_categoria_producto
UNION ALL
SELECT 'stg_cliente', COUNT(*), (SELECT COUNT(*) FROM tienda_jardineria.cliente) FROM stg_cliente
UNION ALL
SELECT 'stg_producto', COUNT(*), (SELECT COUNT(*) FROM tienda_jardineria.producto) FROM stg_producto
UNION ALL
SELECT 'stg_pedido', COUNT(*), (SELECT COUNT(*) FROM tienda_jardineria.pedido) FROM stg_pedido
UNION ALL
SELECT 'stg_detalle_pedido', COUNT(*), (SELECT COUNT(*) FROM tienda_jardineria.detalle_pedido) FROM stg_detalle_pedido;

-- 2. VERIFICAR QUE SEUDONIMIZACIÓN (HABEAS DATA) SE APLICÓ CORRECTAMENTE
-- Verifica que las columnas sensibles midan exactamente 64 caracteres (SHA-256)
SELECT 
    CHAR_LENGTH(ID_cliente_hash) AS longitud_id_hash,
    CHAR_LENGTH(nombre_cliente_hash) AS longitud_nombre_hash,
    CHAR_LENGTH(telefono_hash) AS longitud_telefono_hash,
    COUNT(*) AS total_registros_protegidos
FROM stg_cliente
GROUP BY CHAR_LENGTH(ID_cliente_hash), CHAR_LENGTH(nombre_cliente_hash), CHAR_LENGTH(telefono_hash);

-- 3. PERFILADO DE INTEGRIDAD REFERENCIAL SIN KEYS (Detectar Huérfanos)
-- Como en Staging eliminamos las Foreign Keys, verificamos si hay pedidos sin cliente:
SELECT p.ID_pedido, p.ID_cliente_hash
FROM stg_pedido p
LEFT JOIN stg_cliente c ON p.ID_cliente_hash = c.ID_cliente_hash
WHERE c.ID_cliente_hash IS NULL;

-- 4. CONSERVACIÓN DE ANOMALÍAS DE NEGOCIO (Comprobar errores originales)
-- Pedidos en estado Entregado con fecha_entrega vacía (NULL)
SELECT estado, COUNT(*) AS sin_fecha_entrega
FROM stg_pedido
WHERE fecha_entrega IS NULL OR fecha_entrega = ''
GROUP BY estado;
