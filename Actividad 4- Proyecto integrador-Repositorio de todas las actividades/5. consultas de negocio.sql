
-- SCRIPT 5 - CONSULTAS DE NEGOCIO
USE dw_estrella_jardineria;

-- 1. VENTAS TOTALES POR AÑO Y MES
-- ¿Cuál fue el mejor mes de cada año?

WITH ventas_mes AS (
  SELECT 
    t.anio,
    t.mes,
    t.nombre_mes,
    COUNT(DISTINCT f.id_pedido) AS total_pedidos,
    SUM(f.cantidad) AS total_unidades,
    SUM(f.total) AS total_ventas
  FROM fact_DetallePedido f
  JOIN dim_tiempo t ON f.sk_fecha_pedido = t.sk_tiempo
  GROUP BY t.anio, t.mes, t.nombre_mes
),
ranking AS (
  SELECT *,
    ROW_NUMBER() OVER (PARTITION BY anio ORDER BY total_ventas DESC) AS puesto
  FROM ventas_mes
)
SELECT anio, mes, nombre_mes, total_pedidos, total_unidades, total_ventas
FROM ranking
WHERE puesto = 1
ORDER BY anio;

-- 2. VENTAS POR PAÍS Y CIUDAD
-- Pregunta: ¿Dónde se vende más?

SELECT
  c.pais,
  c.ciudad,
  SUM(f.total) AS total_ventas,
  COUNT(DISTINCT f.id_pedido) AS total_pedidos
FROM fact_DetallePedido f
JOIN dim_cliente c ON f.sk_cliente = c.sk_cliente
GROUP BY c.pais, c.ciudad
ORDER BY total_ventas DESC;

-- 3. VENTAS POR CATEGORÍA DE PRODUCTO
-- Pregunta: ¿Qué categoría deja más plata?

SELECT
  p.Desc_Categoria AS categoria,
  COUNT(DISTINCT f.id_pedido) AS total_pedidos,
  SUM(f.cantidad) AS total_unidades,
  SUM(f.total) AS total_ventas
FROM fact_DetallePedido f
JOIN dim_producto p ON f.sk_producto = p.sk_producto
GROUP BY p.Desc_Categoria
ORDER BY total_ventas DESC;

-- 4. TOP 10 PRODUCTOS MÁS VENDIDOS
-- Pregunta: ¿Qué producto se vende más?
SELECT
  p.nombre AS producto,
  p.Desc_Categoria AS categoria,
  p.dimensiones,
  SUM(f.cantidad) AS total_unidades,
  SUM(f.total) AS total_ventas
FROM fact_DetallePedido f
JOIN dim_producto p ON f.sk_producto = p.sk_producto
GROUP BY p.nombre, p.Desc_Categoria, p.dimensiones
ORDER BY total_unidades DESC
LIMIT 10;

-- 5. VENTAS POR ESTADO DEL PEDIDO
-- Pregunta: ¿Cuánto se perdió por Rechazado / Pendiente?

SELECT
  f.estado,
  COUNT(DISTINCT f.id_pedido) AS total_pedidos,
  SUM(f.total) AS total_ventas
FROM fact_DetallePedido f
GROUP BY f.estado
ORDER BY total_ventas DESC;

-- 6. TIEMPO PROMEDIO DE ENTREGA
-- Pregunta: ¿Cuántos días en promedio nos demoramos en entregar?

SELECT
  COUNT(*) AS pedidos_con_entrega_valida,
  ROUND(AVG(f.dias_entrega), 2) AS promedio_dias_entrega,
  MIN(f.dias_entrega) AS minimo_dias,
  MAX(f.dias_entrega) AS maximo_dias
FROM fact_DetallePedido f
WHERE f.dias_entrega IS NOT NULL;

-- 7. TIEMPO PROMEDIO DE ESPERA vs ENTREGA
-- Pregunta: ¿Cumplimos lo que prometimos?

SELECT
  ROUND(AVG(f.dias_espera), 2) AS promedio_dias_espera_prometidos,
  ROUND(AVG(f.dias_entrega), 2) AS promedio_dias_entrega_reales,
  ROUND(AVG(f.dias_entrega - f.dias_espera), 2) AS diferencia_dias
FROM fact_DetallePedido f
WHERE f.dias_entrega IS NOT NULL AND f.dias_espera IS NOT NULL;

-- 8.Ventas por mes: Entregado VS Pendiente + Rechazado
-- Y al final la diferencia

WITH ventas_mes AS (
  SELECT
    t.anio,
    t.mes,
    t.nombre_mes,
    -- Lo que SÍ se vendió (Entregado)
    SUM(CASE WHEN f.estado = 'Entregado' THEN f.total ELSE 0 END) AS total_entregado,
    COUNT(DISTINCT CASE WHEN f.estado = 'Entregado' THEN f.id_pedido END) AS pedidos_entregado,

    -- Lo que NO se vendió todavía / se perdió (Pendiente + Rechazado)
    SUM(CASE WHEN f.estado IN ('Pendiente','Rechazado') THEN f.total ELSE 0 END) AS total_pendiente_rechazado,
    COUNT(DISTINCT CASE WHEN f.estado IN ('Pendiente','Rechazado') THEN f.id_pedido END) AS pedidos_pendiente_rechazado,

    -- Total de todo
    SUM(f.total) AS total_general
  FROM fact_DetallePedido f
  JOIN dim_tiempo t ON f.sk_fecha_pedido = t.sk_tiempo
  GROUP BY t.anio, t.mes, t.nombre_mes
)
SELECT
  anio,
  mes,
  nombre_mes,
  pedidos_entregado,
  total_entregado,
  pedidos_pendiente_rechazado,
  total_pendiente_rechazado,
  total_general,
  -- La diferencia: lo entregado menos lo que no se vendió
  (total_entregado - total_pendiente_rechazado) AS diferencia_entregado_menos_no_vendido
FROM ventas_mes
ORDER BY anio, mes;

-- RESUMEN TOTAL - Todo separado y con diferencia
SELECT
  SUM(CASE WHEN estado = 'Entregado' THEN total ELSE 0 END) AS total_entregado,
  SUM(CASE WHEN estado = 'Pendiente' THEN total ELSE 0 END) AS total_pendiente,
  SUM(CASE WHEN estado = 'Rechazado' THEN total ELSE 0 END) AS total_rechazado,
  SUM(total) AS total_general,

  SUM(CASE WHEN estado = 'Entregado' THEN total ELSE 0 END)
    - SUM(CASE WHEN estado = 'Pendiente' THEN total ELSE 0 END) AS dif_entregado_vs_pendiente,

  SUM(CASE WHEN estado = 'Entregado' THEN total ELSE 0 END)
    - SUM(CASE WHEN estado = 'Rechazado' THEN total ELSE 0 END) AS dif_entregado_vs_rechazado,

  SUM(CASE WHEN estado = 'Entregado' THEN total ELSE 0 END)
    - (SUM(CASE WHEN estado = 'Pendiente' THEN total ELSE 0 END)
      + SUM(CASE WHEN estado = 'Rechazado' THEN total ELSE 0 END)) AS dif_entregado_vs_pendiente_mas_rechazado

FROM fact_DetallePedido;