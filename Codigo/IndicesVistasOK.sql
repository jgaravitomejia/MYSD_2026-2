--IndicesVistasOK


-- Consultas con vistas

-- CG1. Rentabilidad por categoría en los últimos 6 meses usando las vistas de líneas de venta, productos por tipo y costo promedio
SELECT pt.tipo_producto, pt.categoria,
       SUM(lv.cantidad) AS unidades_vendidas,
       SUM(lv.subtotal) AS total_vendido,
       ROUND(SUM(lv.cantidad * COALESCE(cp.precio_compra_promedio, 0)), 2) AS costo_vendido,
       ROUND(SUM(lv.subtotal) - SUM(lv.cantidad * COALESCE(cp.precio_compra_promedio, 0)), 2) AS ganancia
FROM VW_LINEAS_VENTA lv
JOIN VW_PRODUCTOS_TIPO pt      ON lv.id_producto = pt.id_producto
LEFT JOIN VW_COSTO_PROMEDIO cp ON lv.id_producto = cp.id_producto
WHERE lv.fecha_venta >= CURRENT_DATE - INTERVAL '6 months'
GROUP BY pt.tipo_producto, pt.categoria
ORDER BY ganancia DESC;

-- CG3. Los 10 productos más vendidos en los últimos 3 meses, con las vistas de líneas de venta y productos por tipo
SELECT pt.nombre AS nombre_producto, pt.marca, pt.tipo_producto, pt.categoria,
       SUM(lv.cantidad) AS unidades_vendidas,
       SUM(lv.subtotal) AS ingreso_total
FROM VW_LINEAS_VENTA lv
JOIN VW_PRODUCTOS_TIPO pt ON lv.id_producto = pt.id_producto
WHERE lv.fecha_venta >= CURRENT_DATE - INTERVAL '3 months'
GROUP BY pt.id_producto, pt.nombre, pt.marca, pt.tipo_producto, pt.categoria
ORDER BY unidades_vendidas DESC
LIMIT 10;

-- CG4. Ventas por método de pago del mes anterior, con la vista de líneas de venta
SELECT lv.metodo_pago,
       COUNT(DISTINCT lv.id_venta) AS numero_ventas,
       SUM(lv.subtotal) AS total_ingresos
FROM VW_LINEAS_VENTA lv
WHERE DATE_TRUNC('month', lv.fecha_venta) = DATE_TRUNC('month', CURRENT_DATE - INTERVAL '1 month')
GROUP BY lv.metodo_pago
ORDER BY total_ingresos DESC;

-- CG5. Los 5 clientes que más compraron en el último año con las vistas de líneas de venta y contacto de clientes
SELECT cc.nombre AS nombre_cliente, cc.ciudad,
       COUNT(DISTINCT lv.id_venta) AS numero_compras,
       SUM(lv.subtotal) AS monto_total
FROM VW_LINEAS_VENTA lv
JOIN VW_CLIENTES_CONTACTO cc ON lv.id_cliente = cc.id_cliente
WHERE lv.fecha_venta >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY cc.id_cliente, cc.nombre, cc.ciudad
ORDER BY monto_total DESC
LIMIT 5;

-- CO3. Productos disponibles por tipo y categoría, con la vista de productos por tipo
SELECT id_producto, nombre AS nombre_producto, marca, precio_referencia, stock, tipo_producto, categoria
FROM VW_PRODUCTOS_TIPO
WHERE estado = 'Disponible'
ORDER BY tipo_producto, categoria, nombre_producto;


-- Consultas con índices

-- CO4. Ventas de un cliente: usa el índice de ventas por cliente
EXPLAIN
SELECT id_venta, fecha_venta, estado_venta, metodo_pago
FROM VENTAS
WHERE id_cliente = 1;

-- Ventas del último mes, como filtran las consultas gerenciales, usa el índice de ventas por fecha
EXPLAIN
SELECT id_venta, fecha_venta, metodo_pago
FROM VENTAS
WHERE fecha_venta >= CURRENT_DATE - INTERVAL '1 month';

-- Ubicación principal de un cliente, que se busca al guardar ventas y ubicaciones, usa el índice de ubicaciones por cliente
EXPLAIN
SELECT id_ubicacion
FROM UBICACIONES
WHERE id_cliente = 1 AND es_principal;

-- Ventas entregadas en una ubicación, que se revisa antes de modificarla, usa el índice de ventas por ubicación
EXPLAIN
SELECT id_venta
FROM VENTAS
WHERE id_ubicacion = 3;

-- Ventas de un producto, como agrupa CG3, usa el índice de productos vendidos
EXPLAIN
SELECT id_venta, cantidad
FROM DETALLESDEVENTAS
WHERE id_producto = 5;

-- Compras de un producto, que necesita el costo promedio, usa el índice de productos comprados
EXPLAIN
SELECT id_compra, precio_compra
FROM DETALLESDECOMPRAS
WHERE id_producto = 5;

-- Compras de un proveedor, como en CO1 y CO2
EXPLAIN
SELECT id_compra, fecha_compra
FROM COMPRAS
WHERE id_proveedor = 1;

-- Catalogo con fotos: la vista arma la pagina con una tarjeta <img> por cada producto que tiene imagen
DO $$
DECLARE v_con_imagen INTEGER; v_tarjetas INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_con_imagen FROM PRODUCTOS WHERE imagen IS NOT NULL;
    SELECT (LENGTH(pagina) - LENGTH(REPLACE(pagina, '<img ', ''))) / 5 INTO v_tarjetas FROM VW_CATALOGO_HTML;
    ASSERT v_con_imagen = 69, 'Deberia haber 69 productos con imagen';
    ASSERT v_tarjetas = v_con_imagen, 'La pagina no trae una tarjeta por cada imagen';
    RAISE NOTICE 'Catalogo OK: % productos con imagen y % tarjetas en la pagina', v_con_imagen, v_tarjetas;
END $$;