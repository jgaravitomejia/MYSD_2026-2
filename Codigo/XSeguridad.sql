--XSeguridad


REVOKE ALL ON ALL TABLES IN SCHEMA public FROM administrador, vendedor, encargado_inventario;
REVOKE ALL ON SCHEMA mantener_cliente, mantener_ubicacion, mantener_proveedor, mantener_producto,
    registrar_compra, registrar_venta, registrar_factura FROM administrador, vendedor, encargado_inventario;
REVOKE ALL ON ALL PROCEDURES IN SCHEMA mantener_cliente, mantener_ubicacion, mantener_proveedor, mantener_producto,
    registrar_compra, registrar_venta, registrar_factura FROM administrador, vendedor, encargado_inventario;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA mantener_proveedor, mantener_producto, registrar_compra, registrar_venta
    FROM administrador, vendedor, encargado_inventario;


DROP ROLE IF EXISTS administrador;
DROP ROLE IF EXISTS vendedor;
DROP ROLE IF EXISTS encargado_inventario;