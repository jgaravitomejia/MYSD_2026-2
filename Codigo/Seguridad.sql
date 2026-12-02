--Seguridad
-- Nota: cada actor puede leer las tablas de su área, pero para guardar o cambiar algo
-- tiene que usar sus componentes. 
REVOKE EXECUTE ON ALL PROCEDURES IN SCHEMA mantener_cliente, mantener_ubicacion, mantener_proveedor, mantener_producto,
    registrar_compra, registrar_venta, registrar_factura FROM PUBLIC;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA mantener_proveedor, mantener_producto, registrar_compra, registrar_venta FROM PUBLIC;


-- Administrador: Mantener proveedor y Registrar factura, y retirar los datos de un cliente que lo pide
GRANT USAGE ON SCHEMA mantener_proveedor, registrar_factura TO administrador;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA mantener_proveedor, registrar_factura TO administrador;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA mantener_proveedor TO administrador;
-- Retirar los datos de un cliente no se puede deshacer, por eso solo lo hace el administrador.
-- Del esquema de clientes solo puede usar ese procedimiento, no los demás.
GRANT USAGE ON SCHEMA mantener_cliente TO administrador;
GRANT EXECUTE ON PROCEDURE mantener_cliente.suprimir_datos(INTEGER) TO administrador;
-- Solo lectura sobre las tablas: todo lo que escribe lo hace a través de sus componentes
GRANT SELECT ON PROVEEDORES, UBICACIONES, FACTURAS, FACTURASVENTA, FACTURASCOMPRA TO administrador;
GRANT SELECT ON CLIENTES, COMPRAS, DETALLESDECOMPRAS, VENTAS, DETALLESDEVENTAS TO administrador;
GRANT SELECT ON VW_LINEAS_VENTA, VW_PRODUCTOS_TIPO, VW_COSTO_PROMEDIO, VW_CLIENTES_CONTACTO TO administrador;


-- Vendedor: Mantener cliente, Mantener ubicación y Registrar venta, y consultar los productos disponibles
GRANT USAGE ON SCHEMA mantener_cliente, mantener_ubicacion, registrar_venta, mantener_producto TO vendedor;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA mantener_cliente, mantener_ubicacion, registrar_venta TO vendedor;
-- El vendedor atiende al cliente pero no le borra los datos: eso lo pide al administrador
REVOKE EXECUTE ON PROCEDURE mantener_cliente.suprimir_datos(INTEGER) FROM vendedor;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA registrar_venta TO vendedor;
GRANT EXECUTE ON FUNCTION mantener_producto.consultar_disponibles() TO vendedor;

-- Antes el vendedor podía cambiar los productos directamente, y con eso podía ponerles el precio
-- que quisiera o inventarse unidades sin pasar por ninguna compra. Ahora solo los mira, las
-- unidades se descuentan solas cuando el vendedor registra la venta con su componente.
GRANT SELECT ON UBICACIONES, VENTAS, DETALLESDEVENTAS, PRODUCTOS TO vendedor;
GRANT SELECT ON ROPA, CALZADO, ACCESORIOS, FACTURAS, FACTURASVENTA, VW_PRODUCTOS_TIPO, VW_CATALOGO_HTML TO vendedor;
-- De los clientes el vendedor ve todo menos las notas internas. Para ver el contacto junto con
-- la dirección principal tiene la vista de contacto de clientes.
GRANT SELECT (id_cliente, nombre, telefono, correo, fecha_registro, fecha_retiro) ON CLIENTES TO vendedor;
GRANT SELECT ON VW_CLIENTES_CONTACTO TO vendedor;


-- Encargado de inventario: Mantener producto y Registrar compra
GRANT USAGE ON SCHEMA mantener_producto, registrar_compra TO encargado_inventario;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA mantener_producto, registrar_compra TO encargado_inventario;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA registrar_compra TO encargado_inventario;
-- Igual que los otros dos: lee las tablas de su área y escribe solo con sus componentes
GRANT SELECT ON PRODUCTOS, ROPA, CALZADO, ACCESORIOS TO encargado_inventario;
GRANT SELECT ON COMPRAS, DETALLESDECOMPRAS TO encargado_inventario;
GRANT SELECT ON PROVEEDORES TO encargado_inventario;
-- La vista de productos con su tipo también le sirve: es su inventario visto de una vez
GRANT SELECT ON VW_PRODUCTOS_TIPO TO encargado_inventario;