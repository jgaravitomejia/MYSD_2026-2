--SeguridadNoOK


-- Vendedor
SET ROLE vendedor;
CALL registrar_compra.adicionar(97399, 1, NULL); --error esperado: permiso denegado para el esquema registrar_compra
INSERT INTO COMPRAS (id_compra, id_proveedor) VALUES (97399, 1); --error esperado: permiso denegado para la tabla compras
-- Antes el vendedor sí podía hacer esto y cambiar precio y stock como quisiera
UPDATE PRODUCTOS SET stock = 999, precio_referencia = 1 WHERE id_producto = 12; --error esperado: permiso denegado para la tabla productos
-- Tampoco puede saltarse el componente y meter la venta directo en la tabla
INSERT INTO VENTAS (id_venta, metodo_pago, medio_entrega, id_cliente, id_ubicacion)
    VALUES (97399, 'Efectivo', 'Domicilio', 1, NULL); --error esperado: permiso denegado para la tabla ventas
-- Retirar los datos de un cliente no se puede deshacer: lo hace el Administrador, no el Vendedor
CALL mantener_cliente.suprimir_datos(97301); --error esperado: permiso denegado para el procedimiento suprimir_datos
-- Las notas internas del cliente no son para el vendedor
SELECT notas FROM CLIENTES WHERE id_cliente = 1; --error esperado: permiso denegado para la tabla clientes
RESET ROLE;


-- Encargado de inventario
SET ROLE encargado_inventario;
CALL registrar_venta.cancelar(1); --error esperado: permiso denegado para el esquema registrar_venta
SELECT * FROM CLIENTES; --error esperado: permiso denegado para la tabla clientes
RESET ROLE;


-- Administrador
SET ROLE administrador;
CALL mantener_cliente.eliminar(1); --error esperado: permiso denegado para el procedimiento eliminar (solo puede retirar datos)
UPDATE PRODUCTOS SET stock = 0 WHERE id_producto = 12; --error esperado: permiso denegado para la tabla productos
RESET ROLE;