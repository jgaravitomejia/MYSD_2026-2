--ComponentesNoOK


-- Prueba 1: Mantener cliente, modificar un cliente que no existe
-- Error esperado: El cliente no existe. Como falla, no queda nada a medias.
CALL mantener_cliente.modificar(99999, 'Nadie', '3000000000');


-- Prueba 2: Mantener cliente, adicionar con una ubicación que ya existe (id 1)
-- Error esperado: esa ubicación ya existe. El cliente tampoco debe quedar registrado 
CALL mantener_cliente.adicionar(97201, 'Cliente Incompleto', '3002220001', NULL, NULL,
                                1, 'Calle 1', NULL, 'Bogota', 'Cundinamarca', NULL);
SELECT COUNT(*) AS clientes_97201 
FROM CLIENTES 
WHERE id_cliente = 97201; --verificar 0


-- Prueba 3: Mantener ubicación, adicionar una ubicación sin cliente
-- Error esperado: La ubicación debe pertenecer a un cliente.
CALL mantener_ubicacion.adicionar(97201, NULL, 'Calle 2', NULL, 'Bogota', 'Cundinamarca', NULL, FALSE);


-- Prueba 4: Mantener producto, adicionar calzado de mujer talla 44 (mujer va de 35 a 41)
-- Error esperado: la talla no corresponde al género. El producto tampoco debe quedar registrado 
CALL mantener_producto.adicionar_calzado(97201, 'Bota Prueba', NULL, 200000, 'Pytar', 5, NULL, 44, 'Mujer', 'Bota', NULL);
SELECT COUNT(*) AS productos_97201 
FROM PRODUCTOS 
WHERE id_producto = 97201; --verificar 0


-- Prueba 5: Registrar venta, agregar productos a la venta 1 de PoblarOK, que ya está Completada
-- Error esperado: Solo se pueden agregar productos a una venta Pendiente.
CALL registrar_venta.adicionar_producto(1, 12, 1, 50000, NULL);


-- Prueba 6: Registrar factura, eliminar la factura 1 de PoblarOK, que está Pagada
-- Error esperado: Una factura pagada no se puede eliminar.
CALL registrar_factura.eliminar(1);



-- Prueba 7: Registrar venta, registrar un pedido cuyo segundo producto no tiene stock
-- Error esperado: No hay stock suficiente del producto para esta venta.
SELECT stock AS stock_antes 
FROM PRODUCTOS 
WHERE id_producto = 12 \gset
CALL registrar_venta.registrar_pedido(97202, 1, 'Efectivo', 'Domicilio', NULL, NULL,
                                      ARRAY[12, 13], ARRAY[1, 999999], ARRAY[50000, 60000]);
SELECT COUNT(*) AS ventas_97202 
FROM VENTAS 
WHERE id_venta = 97202; --verificar 0
SELECT stock = :stock_antes AS stock_intacto FROM PRODUCTOS WHERE id_producto = 12; --verificar true
