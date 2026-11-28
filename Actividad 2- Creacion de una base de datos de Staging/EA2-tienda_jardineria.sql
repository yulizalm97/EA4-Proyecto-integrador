USE tienda_jardineria;
-- Perfilamiento de tablas:
-- TABLA CATEGORÍA PRODUCTO
-- Técnica de Columnas

--  Metadatos 
SELECT 
    CONCAT(
        'SELECT \'', COLUMN_NAME, '\' AS columna, ',
        '\'', DATA_TYPE, '\' AS tipo_dato, ',
        'COUNT(*) AS total_filas, ',
        'COUNT(', COLUMN_NAME, ') AS registros_con_datos, ',
        'COUNT(*) - COUNT(', COLUMN_NAME, ') AS nulos_reales, ',
        'COUNT(DISTINCT ', COLUMN_NAME, ') AS valores_unicos, ',
        IF(DATA_TYPE IN ('int', 'bigint', 'decimal', 'float', 'double'), 
            CONCAT('CAST(MIN(', COLUMN_NAME, ') AS CHAR) AS min_valor, CAST(MAX(', COLUMN_NAME, ') AS CHAR) AS max_valor, CAST(AVG(', COLUMN_NAME, ') AS CHAR) AS promedio_o_long_media '),
            CONCAT('CAST(MIN(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS min_longitud, CAST(MAX(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS max_longitud, CAST(AVG(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS promedio_o_long_media ')
        ),
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_de_perfilamiento
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME = 'categoria_producto';    

-- columna Desc_Categoria
    SELECT 
    'Desc_Categoria' AS columna, 
    'varchar' AS tipo_dato,
     COUNT(*) AS total_filas, 
     COUNT(Desc_Categoria) AS registros_con_datos,
     COUNT(*) - COUNT(Desc_Categoria) AS nulos_reales,
      COUNT(DISTINCT Desc_Categoria) AS valores_unicos, 
      CAST(MIN(CHAR_LENGTH(Desc_Categoria)) AS CHAR) AS min_longitud, 
      CAST(MAX(CHAR_LENGTH(Desc_Categoria)) AS CHAR) AS max_longitud, 
      CAST(AVG(CHAR_LENGTH(Desc_Categoria)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.categoria_producto
    UNION ALL
-- columna Id_Categoria
SELECT 
'Id_Categoria' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(Id_Categoria) AS registros_con_datos, 
COUNT(*) - COUNT(Id_Categoria) AS nulos_reales, 
COUNT(DISTINCT Id_Categoria) AS valores_unicos, 
CAST(MIN(Id_Categoria) AS CHAR) AS min_valor, 
CAST(MAX(Id_Categoria) AS CHAR) AS max_valor, 
CAST(AVG(Id_Categoria) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.categoria_producto;

-- TABLA CLIENTE 
-- Técnica de Columnas
SELECT 
    CONCAT(
        'SELECT \'', COLUMN_NAME, '\' AS columna, ',
        '\'', DATA_TYPE, '\' AS tipo_dato, ',
        'COUNT(*) AS total_filas, ',
        'COUNT(', COLUMN_NAME, ') AS registros_con_datos, ',
        'COUNT(*) - COUNT(', COLUMN_NAME, ') AS nulos_reales, ',
        'COUNT(DISTINCT ', COLUMN_NAME, ') AS valores_unicos, ',
        IF(DATA_TYPE IN ('int', 'bigint', 'decimal', 'float', 'double'), 
            CONCAT('CAST(MIN(', COLUMN_NAME, ') AS CHAR) AS min_valor, CAST(MAX(', COLUMN_NAME, ') AS CHAR) AS max_valor, CAST(AVG(', COLUMN_NAME, ') AS CHAR) AS promedio_o_long_media '),
            CONCAT('CAST(MIN(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS min_longitud, CAST(MAX(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS max_longitud, CAST(AVG(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS promedio_o_long_media ')
        ),
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_de_perfilamiento
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME = 'cliente';    

-- columna ciudad
SELECT
'ciudad' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ciudad) AS registros_con_datos, 
COUNT(*) - COUNT(ciudad) AS nulos_reales, 
COUNT(DISTINCT ciudad) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(ciudad)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(ciudad)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(ciudad)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna ID_cliente
SELECT 'ID_cliente' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_cliente) AS registros_con_datos, 
COUNT(*) - COUNT(ID_cliente) AS nulos_reales, 
COUNT(DISTINCT ID_cliente) AS valores_unicos, 
CAST(MIN(ID_cliente) AS CHAR) AS min_valor, 
CAST(MAX(ID_cliente) AS CHAR) AS max_valor, 
CAST(AVG(ID_cliente) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna ID_empleado_rep_ventas
SELECT 
'ID_empleado_rep_ventas' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_empleado_rep_ventas) AS registros_con_datos, 
COUNT(*) - COUNT(ID_empleado_rep_ventas) AS nulos_reales, 
COUNT(DISTINCT ID_empleado_rep_ventas) AS valores_unicos, 
CAST(MIN(ID_empleado_rep_ventas) AS CHAR) AS min_valor, 
CAST(MAX(ID_empleado_rep_ventas) AS CHAR) AS max_valor, 
CAST(AVG(ID_empleado_rep_ventas) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna limite_credito
SELECT 'limite_credito' AS columna, 
'decimal' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(limite_credito) AS registros_con_datos, 
COUNT(*) - COUNT(limite_credito) AS nulos_reales, 
COUNT(DISTINCT limite_credito) AS valores_unicos, 
CAST(MIN(limite_credito) AS CHAR) AS min_valor, 
CAST(MAX(limite_credito) AS CHAR) AS max_valor, 
CAST(AVG(limite_credito) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna nombre_cliente
SELECT 
'nombre_cliente' AS columna,
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(nombre_cliente) AS registros_con_datos, 
COUNT(*) - COUNT(nombre_cliente) AS nulos_reales, 
COUNT(DISTINCT nombre_cliente) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(nombre_cliente)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(nombre_cliente)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(nombre_cliente)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna pais
SELECT 
'pais' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(pais) AS registros_con_datos, 
COUNT(*) - COUNT(pais) AS nulos_reales, 
COUNT(DISTINCT pais) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(pais)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(pais)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(pais)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna region
SELECT 
'region' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(region) AS registros_con_datos, 
COUNT(*) - COUNT(region) AS nulos_reales, 
COUNT(DISTINCT region) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(region)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(region)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(region)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente
UNION ALL
-- columna telefono
SELECT 
'telefono' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(telefono) AS registros_con_datos, 
COUNT(*) - COUNT(telefono) AS nulos_reales, 
COUNT(DISTINCT telefono) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(telefono)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(telefono)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(telefono)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.cliente;

-- TABLA detalle_pedido
-- Técnica de Columnas

-- Metadatos 
SELECT 
    CONCAT(
        'SELECT \'', COLUMN_NAME, '\' AS columna, ',
        '\'', DATA_TYPE, '\' AS tipo_dato, ',
        'COUNT(*) AS total_filas, ',
        'COUNT(', COLUMN_NAME, ') AS registros_con_datos, ',
        'COUNT(*) - COUNT(', COLUMN_NAME, ') AS nulos_reales, ',
        'COUNT(DISTINCT ', COLUMN_NAME, ') AS valores_unicos, ',
        IF(DATA_TYPE IN ('int', 'bigint', 'decimal', 'float', 'double'), 
            CONCAT('CAST(MIN(', COLUMN_NAME, ') AS CHAR) AS min_valor, CAST(MAX(', COLUMN_NAME, ') AS CHAR) AS max_valor, CAST(AVG(', COLUMN_NAME, ') AS CHAR) AS promedio_o_long_media '),
            CONCAT('CAST(MIN(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS min_longitud, CAST(MAX(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS max_longitud, CAST(AVG(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS promedio_o_long_media ')
        ),
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_de_perfilamiento
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME = 'detalle_pedido';   

-- columna cantidad
SELECT 'cantidad' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(cantidad) AS registros_con_datos, 
COUNT(*) - COUNT(cantidad) AS nulos_reales, 
COUNT(DISTINCT cantidad) AS valores_unicos, 
CAST(MIN(cantidad) AS CHAR) AS min_valor, 
CAST(MAX(cantidad) AS CHAR) AS max_valor, 
CAST(AVG(cantidad) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido
UNION ALL
-- columna ID_detalle_pedido
SELECT 
'ID_detalle_pedido' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_detalle_pedido) AS registros_con_datos, 
COUNT(*) - COUNT(ID_detalle_pedido) AS nulos_reales, 
COUNT(DISTINCT ID_detalle_pedido) AS valores_unicos, 
CAST(MIN(ID_detalle_pedido) AS CHAR) AS min_valor, 
CAST(MAX(ID_detalle_pedido) AS CHAR) AS max_valor, 
CAST(AVG(ID_detalle_pedido) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido
UNION ALL
-- columna ID_pedido
SELECT 
'ID_pedido' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_pedido) AS registros_con_datos, 
COUNT(*) - COUNT(ID_pedido) AS nulos_reales, 
COUNT(DISTINCT ID_pedido) AS valores_unicos, 
CAST(MIN(ID_pedido) AS CHAR) AS min_valor, 
CAST(MAX(ID_pedido) AS CHAR) AS max_valor, 
CAST(AVG(ID_pedido) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido
UNION ALL
-- columna ID_producto
SELECT 
'ID_producto' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_producto) AS registros_con_datos, 
COUNT(*) - COUNT(ID_producto) AS nulos_reales, 
COUNT(DISTINCT ID_producto) AS valores_unicos, 
CAST(MIN(ID_producto) AS CHAR) AS min_valor, 
CAST(MAX(ID_producto) AS CHAR) AS max_valor, 
CAST(AVG(ID_producto) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido
UNION ALL
-- columna numero_linea
SELECT 
'numero_linea' AS columna, 
'smallint' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(numero_linea) AS registros_con_datos, 
COUNT(*) - COUNT(numero_linea) AS nulos_reales, 
COUNT(DISTINCT numero_linea) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(numero_linea)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(numero_linea)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(numero_linea)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido
UNION ALL
-- columna precio_unidad
SELECT 
'precio_unidad' AS columna, 
'decimal' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(precio_unidad) AS registros_con_datos, 
COUNT(*) - COUNT(precio_unidad) AS nulos_reales, 
COUNT(DISTINCT precio_unidad) AS valores_unicos, 
CAST(MIN(precio_unidad) AS CHAR) AS min_valor, 
CAST(MAX(precio_unidad) AS CHAR) AS max_valor, 
CAST(AVG(precio_unidad) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.detalle_pedido;

-- TABLA pedido
-- Técnica de Columnas

--  Metadatos 
SELECT 
    CONCAT(
        'SELECT \'', COLUMN_NAME, '\' AS columna, ',
        '\'', DATA_TYPE, '\' AS tipo_dato, ',
        'COUNT(*) AS total_filas, ',
        'COUNT(', COLUMN_NAME, ') AS registros_con_datos, ',
        'COUNT(*) - COUNT(', COLUMN_NAME, ') AS nulos_reales, ',
        'COUNT(DISTINCT ', COLUMN_NAME, ') AS valores_unicos, ',
        IF(DATA_TYPE IN ('int', 'bigint', 'decimal', 'float', 'double'), 
            CONCAT('CAST(MIN(', COLUMN_NAME, ') AS CHAR) AS min_valor, CAST(MAX(', COLUMN_NAME, ') AS CHAR) AS max_valor, CAST(AVG(', COLUMN_NAME, ') AS CHAR) AS promedio_o_long_media '),
            CONCAT('CAST(MIN(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS min_longitud, CAST(MAX(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS max_longitud, CAST(AVG(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS promedio_o_long_media ')
        ),
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_de_perfilamiento
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME = 'pedido';  
-- columna estado
SELECT 
'estado' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(estado) AS registros_con_datos, 
COUNT(*) - COUNT(estado) AS nulos_reales, 
COUNT(DISTINCT estado) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(estado)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(estado)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(estado)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido
UNION ALL
-- columna fecha_entrega
SELECT 
'fecha_entrega' AS columna, 
'date' AS tipo_dato, COUNT(*) AS total_filas, 
COUNT(fecha_entrega) AS registros_con_datos, 
COUNT(*) - COUNT(fecha_entrega) AS nulos_reales, 
COUNT(DISTINCT fecha_entrega) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(fecha_entrega)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(fecha_entrega)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(fecha_entrega)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido
UNION ALL
-- columna fecha_esperada
SELECT 
'fecha_esperada' AS columna, 
'date' AS tipo_dato, COUNT(*) AS total_filas, 
COUNT(fecha_esperada) AS registros_con_datos, 
COUNT(*) - COUNT(fecha_esperada) AS nulos_reales, 
COUNT(DISTINCT fecha_esperada) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(fecha_esperada)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(fecha_esperada)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(fecha_esperada)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido
UNION ALL
-- columna fecha_pedido
SELECT 'fecha_pedido' AS columna, 
'date' AS tipo_dato, COUNT(*) AS total_filas, 
COUNT(fecha_pedido) AS registros_con_datos, 
COUNT(*) - COUNT(fecha_pedido) AS nulos_reales, 
COUNT(DISTINCT fecha_pedido) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(fecha_pedido)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(fecha_pedido)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(fecha_pedido)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido
UNION ALL
-- columna ID_cliente
SELECT 'ID_cliente' AS columna, 
'int' AS tipo_dato, COUNT(*) AS total_filas, 
COUNT(ID_cliente) AS registros_con_datos, 
COUNT(*) - COUNT(ID_cliente) AS nulos_reales, 
COUNT(DISTINCT ID_cliente) AS valores_unicos, 
CAST(MIN(ID_cliente) AS CHAR) AS min_valor, 
CAST(MAX(ID_cliente) AS CHAR) AS max_valor, 
CAST(AVG(ID_cliente) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido
UNION ALL
-- columna ID_pedido
SELECT 'ID_pedido' AS columna, 
'int' AS tipo_dato, COUNT(*) AS total_filas, 
COUNT(ID_pedido) AS registros_con_datos, 
COUNT(*) - COUNT(ID_pedido) AS nulos_reales, 
COUNT(DISTINCT ID_pedido) AS valores_unicos, 
CAST(MIN(ID_pedido) AS CHAR) AS min_valor, 
CAST(MAX(ID_pedido) AS CHAR) AS max_valor, 
CAST(AVG(ID_pedido) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.pedido;

-- TABLA producto
-- Técnica de Columnas

--  Metadatos 
SELECT 
    CONCAT(
        'SELECT \'', COLUMN_NAME, '\' AS columna, ',
        '\'', DATA_TYPE, '\' AS tipo_dato, ',
        'COUNT(*) AS total_filas, ',
        'COUNT(', COLUMN_NAME, ') AS registros_con_datos, ',
        'COUNT(*) - COUNT(', COLUMN_NAME, ') AS nulos_reales, ',
        'COUNT(DISTINCT ', COLUMN_NAME, ') AS valores_unicos, ',
        IF(DATA_TYPE IN ('int', 'bigint', 'decimal', 'float', 'double'), 
            CONCAT('CAST(MIN(', COLUMN_NAME, ') AS CHAR) AS min_valor, CAST(MAX(', COLUMN_NAME, ') AS CHAR) AS max_valor, CAST(AVG(', COLUMN_NAME, ') AS CHAR) AS promedio_o_long_media '),
            CONCAT('CAST(MIN(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS min_longitud, CAST(MAX(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS max_longitud, CAST(AVG(CHAR_LENGTH(', COLUMN_NAME, ')) AS CHAR) AS promedio_o_long_media ')
        ),
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_de_perfilamiento
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME = 'producto';

-- columna cantidad_en_stock
SELECT 
'cantidad_en_stock' AS columna, 
'smallint' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(cantidad_en_stock) AS registros_con_datos, 
COUNT(*) - COUNT(cantidad_en_stock) AS nulos_reales, 
COUNT(DISTINCT cantidad_en_stock) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(cantidad_en_stock)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(cantidad_en_stock)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(cantidad_en_stock)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- columna categoria
SELECT 
'Categoria' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(Categoria) AS registros_con_datos, 
COUNT(*) - COUNT(Categoria) AS nulos_reales, 
COUNT(DISTINCT Categoria) AS valores_unicos, 
CAST(MIN(Categoria) AS CHAR) AS min_valor, 
CAST(MAX(Categoria) AS CHAR) AS max_valor, 
CAST(AVG(Categoria) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- código producto
SELECT 
'CodigoProducto' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(CodigoProducto) AS registros_con_datos, 
COUNT(*) - COUNT(CodigoProducto) AS nulos_reales, 
COUNT(DISTINCT CodigoProducto) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(CodigoProducto)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(CodigoProducto)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(CodigoProducto)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- columna dimensiones
SELECT 
'dimensiones' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(dimensiones) AS registros_con_datos, 
COUNT(*) - COUNT(dimensiones) AS nulos_reales, 
COUNT(DISTINCT dimensiones) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(dimensiones)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(dimensiones)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(dimensiones)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- ID_producto
SELECT 
'ID_producto' AS columna, 
'int' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(ID_producto) AS registros_con_datos, 
COUNT(*) - COUNT(ID_producto) AS nulos_reales, 
COUNT(DISTINCT ID_producto) AS valores_unicos, 
CAST(MIN(ID_producto) AS CHAR) AS min_valor, 
CAST(MAX(ID_producto) AS CHAR) AS max_valor, 
CAST(AVG(ID_producto) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- columna nombre
SELECT 
'nombre' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(nombre) AS registros_con_datos, 
COUNT(*) - COUNT(nombre) AS nulos_reales, 
COUNT(DISTINCT nombre) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(nombre)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(nombre)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(nombre)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- columna precio_proveedor
SELECT 'precio_proveedor' 
AS columna, 'decimal' AS tipo_dato, 
COUNT(*) AS total_filas, COUNT(precio_proveedor) AS registros_con_datos, 
COUNT(*) - COUNT(precio_proveedor) AS nulos_reales, 
COUNT(DISTINCT precio_proveedor) AS valores_unicos, 
CAST(MIN(precio_proveedor) AS CHAR) AS min_valor, 
CAST(MAX(precio_proveedor) AS CHAR) AS max_valor, 
CAST(AVG(precio_proveedor) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- precio_venta
SELECT 
'precio_venta' AS columna, 
'decimal' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(precio_venta) AS registros_con_datos, 
COUNT(*) - COUNT(precio_venta) AS nulos_reales, 
COUNT(DISTINCT precio_venta) AS valores_unicos, 
CAST(MIN(precio_venta) AS CHAR) AS min_valor, 
CAST(MAX(precio_venta) AS CHAR) AS max_valor, 
CAST(AVG(precio_venta) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto
UNION ALL
-- proveedor
SELECT 
'proveedor' AS columna, 
'varchar' AS tipo_dato, 
COUNT(*) AS total_filas, 
COUNT(proveedor) AS registros_con_datos, 
COUNT(*) - COUNT(proveedor) AS nulos_reales, 
COUNT(DISTINCT proveedor) AS valores_unicos, 
CAST(MIN(CHAR_LENGTH(proveedor)) AS CHAR) AS min_longitud, 
CAST(MAX(CHAR_LENGTH(proveedor)) AS CHAR) AS max_longitud, 
CAST(AVG(CHAR_LENGTH(proveedor)) AS CHAR) AS promedio_o_long_media FROM tienda_jardineria.producto;

-- consulta reglas not null
SELECT 
    TABLE_NAME AS tabla,
    COLUMN_NAME AS columna,
    DATA_TYPE AS tipo_dato,
    IS_NULLABLE AS acepta_nulos -- 'NO' significa que la regla es NOT NULL, 'YES' que sí los acepta
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME IN ('categoria_producto', 'cliente', 'detalle_pedido', 'pedido', 'producto'); 

-- consulta cadena vacía 
SELECT 
    CONCAT(
        'SELECT \'', TABLE_NAME, '\' AS tabla, ',
        '\'', COLUMN_NAME, '\' AS columna, ',
        'SUM(CASE WHEN ', COLUMN_NAME, ' = \'\' THEN 1 ELSE 0 END) AS conteo_textos_vacios ',
        'FROM ', TABLE_SCHEMA, '.', TABLE_NAME, ''
    ) AS sql_textos_vacios
FROM 
    INFORMATION_SCHEMA.COLUMNS 
WHERE 
    TABLE_SCHEMA = 'tienda_jardineria' 
    AND TABLE_NAME IN ('categoria_producto', 'cliente', 'detalle_pedido', 'pedido', 'producto') 
    AND DATA_TYPE IN ('varchar', 'char', 'text', 'tinytext', 'mediumtext', 'longtext'); 
 
-- categoria_producto
SELECT 
    'categoria_producto' AS tabla, 
    'Desc_Categoria' AS columna,
    (SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'categoria_producto' AND COLUMN_NAME = 'Desc_Categoria') AS acepta_nulos_metadatos,
    COUNT(*) AS total_filas,
    SUM(CASE WHEN Desc_Categoria = '' THEN 1 ELSE 0 END) AS conteo_textos_vacios
FROM categoria_producto

UNION ALL

-- Cliente
SELECT 
    'cliente' AS tabla, 
    'nombre_cliente' AS columna, 
    (SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'cliente' AND COLUMN_NAME = 'nombre_cliente') AS acepta_nulos_metadatos,
    COUNT(*) AS total_filas,
    SUM(CASE WHEN nombre_cliente = '' THEN 1 ELSE 0 END) AS conteo_textos_vacios
FROM cliente

UNION ALL

-- pedido
SELECT 
    'pedido' AS tabla, 
    'estado' AS columna, 
    (SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'pedido' AND COLUMN_NAME = 'estado') AS acepta_nulos_metadatos,
    COUNT(*) AS total_filas,
    SUM(CASE WHEN estado = '' THEN 1 ELSE 0 END) AS conteo_textos_vacios
FROM pedido

UNION ALL

-- Producto
SELECT 
    'producto' AS tabla, 
    'nombre' AS columna, 
    (SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'producto' AND COLUMN_NAME = 'nombre') AS acepta_nulos_metadatos,
    COUNT(*) AS total_filas,
    SUM(CASE WHEN nombre = '' THEN 1 ELSE 0 END) AS conteo_textos_vacios
FROM producto

UNION ALL

-- Producto
SELECT 
    'producto' AS tabla, 
    'proveedor' AS columna, 
    (SELECT IS_NULLABLE FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'producto' AND COLUMN_NAME = 'proveedor') AS acepta_nulos_metadatos,
    COUNT(*) AS total_filas,
    SUM(CASE WHEN proveedor = '' THEN 1 ELSE 0 END) AS conteo_textos_vacios
FROM producto;

-- inspección visual de la conformación de las tablas
SHOW CREATE TABLE categoria_producto;
SHOW CREATE TABLE cliente;
SHOW CREATE TABLE detalle_pedido;
SHOW CREATE TABLE pedido;
SHOW CREATE TABLE producto;

-- frecuencia de la ciudad en cliente

SELECT 
    ciudad, 
    COUNT(*) AS frecuencia,
    ROUND((COUNT(*) * 100.0 / (SELECT COUNT(*) FROM cliente)), 2) AS porcentaje
FROM cliente
GROUP BY ciudad
ORDER BY frecuencia DESC;

-- frecuencia de limite de credito en cliente

SELECT 
    limite_credito, 
    COUNT(*) AS frecuencia,
    ROUND((COUNT(*) * 100.0 / (SELECT COUNT(*) FROM cliente)), 2) AS porcentaje
FROM cliente
GROUP BY limite_credito
ORDER BY frecuencia DESC;

-- tecnica entre columnas
-- tabla cliente 
-- ¿cuántos clientes hay por ciudad?
SELECT 
    ciudad, 
    COUNT(nombre_cliente) AS total_clientes,
    GROUP_CONCAT(nombre_cliente SEPARATOR ', ') AS clientes
FROM cliente
GROUP BY ciudad
ORDER BY total_clientes DESC;

-- tabla detalle pedido
-- ¿se puede ver el ID producto con más unidades vendidas?
SELECT
    ID_producto,
    SUM(cantidad) AS total_unidades_vendidas,
    COUNT(*) AS veces_que_aparece_en_pedidos,
    AVG(precio_unidad) AS precio_promedio
FROM Detalle_pedido
GROUP BY ID_producto
ORDER BY total_unidades_vendidas DESC
LIMIT 5;

-- tabla pedido
-- la fecha de entrega se alinea con el estado del pedido

SELECT
    estado,
    COUNT(*) AS total_pedidos,
    SUM(CASE WHEN fecha_entrega IS NULL THEN 1 ELSE 0 END) AS sin_fecha_entrega,
    SUM(CASE WHEN fecha_entrega IS NOT NULL THEN 1 ELSE 0 END) AS con_fecha_entrega,
    AVG(DATEDIFF(fecha_entrega, fecha_esperada)) AS dias_de_retraso_promedio
FROM Pedido
GROUP BY estado;

-- tabla producto
-- ¿cuántos productos tiene un proveedor?
SELECT 
    proveedor,
    COUNT(CodigoProducto) AS cantidad_productos
FROM Producto
GROUP BY proveedor
ORDER BY cantidad_productos DESC;

-- Técnica de validación
-- Tabla cliente.
-- ¿un cliente tiene más de una ciudad?
SELECT 
    nombre_cliente,
    COUNT(DISTINCT ciudad) AS cantidad_ciudades
FROM cliente
GROUP BY nombre_cliente
HAVING COUNT(DISTINCT ciudad) > 1;

-- tabla detalle pedido
-- verificación de que se reporten cantidades y precios válidos en una transacción.
SELECT
    CASE
        WHEN cantidad <= 0 AND precio_unidad <= 0 THEN 'Ambos inválidos'
        WHEN cantidad <= 0 THEN 'Cantidad inválida'
        WHEN precio_unidad <= 0 THEN 'Precio inválido'
    END AS tipo_error,
    COUNT(*) AS total
FROM tienda_jardineria.detalle_pedido
WHERE cantidad <= 0 OR precio_unidad <= 0
GROUP BY tipo_error;

-- tabla pedido
-- Incoherencias cronológicas en fechas
SELECT ID_pedido, fecha_pedido, fecha_esperada, fecha_entrega
FROM Pedido
WHERE fecha_entrega < fecha_pedido 
   OR fecha_esperada < fecha_pedido;

-- tabla producto
-- validación producto sin proveedor
SELECT CodigoProducto, proveedor
FROM Producto
WHERE proveedor IS NULL
   OR proveedor = ''
   OR CodigoProducto IS NULL
   OR CodigoProducto = '';

 -- Técnica entre tablas
 -- perfilado de integralidad

 -- Buscar pedidos que no pertenecen a ningún cliente válido
SELECT p.ID_pedido 
FROM pedido p 
LEFT JOIN cliente c ON p.ID_cliente = c.ID_cliente 
WHERE c.ID_cliente IS NULL;

-- Buscar clientes sin ningún pedido registrado (clientes inactivos)
SELECT c.ID_cliente, c.nombre_cliente 
FROM cliente c 
LEFT JOIN pedido p ON c.ID_cliente = p.ID_cliente 
WHERE p.ID_pedido IS NULL;

-- perfilado cobertura relacional (métricas de unión)
-- Clientes
SELECT COUNT(*) AS total_clientes,
       (SELECT COUNT(DISTINCT ID_cliente) FROM Pedido) AS clientes_con_compras
FROM Cliente;

-- Productos
SELECT COUNT(*) AS productos_catalogados,
       (SELECT COUNT(DISTINCT ID_producto) FROM Detalle_pedido) AS productos_vendidos
FROM Producto;

-- creacion de vista para consolidar la información obtenida
CREATE OR REPLACE VIEW vista_perfilamiento_ventas AS
SELECT 
    c.ID_cliente,
    c.nombre_cliente,
    c.ciudad,
    c.pais,
    c.limite_credito,
    p.ID_pedido,
    p.fecha_pedido,
    p.estado,
    pr.ID_producto,
    pr.nombre AS nombre_producto,
    dp.cantidad,
    dp.precio_unidad,
    (dp.cantidad * dp.precio_unidad) AS subtotal_linea
FROM cliente c
INNER JOIN pedido p ON c.ID_cliente = p.ID_cliente
INNER JOIN detalle_pedido dp ON p.ID_pedido = dp.ID_pedido
INNER JOIN producto pr ON dp.ID_producto = pr.ID_producto;