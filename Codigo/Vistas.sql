--Vistas


-- Cada producto con su tipo (Ropa, Calzado o Accesorio) y su categoría.

CREATE OR REPLACE VIEW VW_PRODUCTOS_TIPO AS
SELECT p.id_producto, p.nombre, p.marca, p.precio_referencia, p.stock, p.estado,
       CASE
           WHEN r.id_producto IS NOT NULL THEN 'Ropa'
           WHEN c.id_producto IS NOT NULL THEN 'Calzado'
           WHEN a.id_producto IS NOT NULL THEN 'Accesorio'
       END AS tipo_producto,
       COALESCE(r.categoria_ropa, c.categoria_calzado, a.categoria) AS categoria
FROM PRODUCTOS p
LEFT JOIN ROPA r       ON p.id_producto = r.id_producto
LEFT JOIN CALZADO c    ON p.id_producto = c.id_producto
LEFT JOIN ACCESORIOS a ON p.id_producto = a.id_producto;

-- Cada producto vendido en ventas no canceladas, con su subtotal: cantidad por precio, menos el descuento.

CREATE OR REPLACE VIEW VW_LINEAS_VENTA AS
SELECT v.id_venta, v.fecha_venta, v.metodo_pago, v.id_cliente,
       dv.id_producto, dv.cantidad, dv.precio_venta, dv.descuento,
       dv.cantidad * dv.precio_venta - COALESCE(dv.descuento, 0) AS subtotal
FROM VENTAS v
JOIN DETALLESDEVENTAS dv ON v.id_venta = dv.id_venta
WHERE v.estado_venta <> 'Cancelada';

-- Precio de compra promedio de cada producto en compras no canceladas.
-- La consulta gerencial 1 lo usa para calcular el costo de lo vendido y la ganancia.  
CREATE OR REPLACE VIEW VW_COSTO_PROMEDIO AS
SELECT dc.id_producto,
       SUM(dc.cantidad * dc.precio_compra) / SUM(dc.cantidad) AS precio_compra_promedio
FROM DETALLESDECOMPRAS dc
JOIN COMPRAS co ON dc.id_compra = co.id_compra
WHERE co.estado_compra <> 'Cancelada'
GROUP BY dc.id_producto;

-- Cada cliente con los datos de su ubicación principal, sin las notas internas.
-- La consulta gerencial 5 la usa para saber la ciudad. El vendedor puede verla, y de los clientes
-- solo ve los datos que no son internos, es decir, todo menos las notas
CREATE OR REPLACE VIEW VW_CLIENTES_CONTACTO AS
SELECT c.id_cliente, c.nombre, c.telefono, c.correo,
       u.calle, u.barrio, u.ciudad, u.departamento
FROM CLIENTES c
LEFT JOIN UBICACIONES u ON u.id_cliente = c.id_cliente AND u.es_principal;


-- Catalogo de productos con su foto, como una pagina web lista para abrir en el navegador.
-- Solo salen los productos que tienen imagen. Cada foto va dentro de la misma pagina (base64),
-- asi que no necesita archivos aparte. Se abre con ver_catalogo.bat, que guarda el resultado
-- en un .html y lo muestra, porque pgAdmin solo muestra las imagenes como [binary data].
CREATE OR REPLACE VIEW VW_CATALOGO_HTML AS
SELECT '<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Catalogo Pytar-Shop</title>'
    || '<style>body{font-family:Arial,sans-serif;background:#f4f4f4;margin:20px}'
    || 'h1{text-align:center}'
    || '.grid{display:flex;flex-wrap:wrap;gap:16px;justify-content:center}'
    || '.card{background:#fff;border-radius:8px;box-shadow:0 1px 4px #0003;width:230px;padding:10px;text-align:center}'
    || '.card img{width:210px;height:210px;object-fit:cover;border-radius:6px}'
    || '.card h3{margin:8px 0 2px;font-size:15px}.card p{margin:2px 0;font-size:13px;color:#555}'
    || '.card .precio{font-size:16px;font-weight:bold;color:#000}</style></head><body>'
    || '<h1>Catalogo Pytar-Shop</h1><div class="grid">'
    || COALESCE(string_agg(t.tarjeta, '' ORDER BY t.tipo_producto, t.categoria, t.nombre),
                '<p>No hay productos con imagen.</p>')
    || '</div></body></html>' AS pagina
FROM (
    SELECT pt.tipo_producto, pt.categoria, pt.nombre,
           '<div class="card"><img src="data:image/jpeg;base64,' || REPLACE(ENCODE(p.imagen, 'base64'), E'\n', '') || '">'
           || '<h3>' || pt.nombre || '</h3>'
           || '<p>' || pt.tipo_producto || ' - ' || pt.categoria || '</p>'
           || '<p>' || COALESCE(p.descripcion->>'texto', '') || '</p>'
           || '<p>Color: ' || COALESCE(p.descripcion->>'color', 'sin dato') || '</p>'
           || '<p class="precio">$' || TO_CHAR(pt.precio_referencia, 'FM999G999G999') || '</p>'
           || '<p>Ref. ' || pt.id_producto || ' - ' || pt.estado || ' - stock ' || pt.stock || '</p></div>' AS tarjeta
    FROM VW_PRODUCTOS_TIPO pt
    JOIN PRODUCTOS p ON p.id_producto = pt.id_producto
    WHERE p.imagen IS NOT NULL
) t;