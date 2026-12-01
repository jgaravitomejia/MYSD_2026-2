--ComponentesOK


-- Prueba 1: Mantener cliente. El cliente se registra con su primera ubicación, que queda como principal
DO $$
BEGIN
    CALL mantener_cliente.adicionar(97101, 'Cliente Prueba', '3001110001', NULL, NULL,
                                    97101, 'Calle 10 #5-20', NULL, 'Bogota', 'Cundinamarca', NULL);
    ASSERT (SELECT es_principal FROM UBICACIONES WHERE id_ubicacion = 97101), 'La ubicacion no quedo como principal';
    RAISE NOTICE 'Prueba 1 OK: el cliente 97101 quedo registrado con su ubicacion principal 97101';
END $$;


-- Prueba 2: Mantener ubicación. Al marcar otra ubicación como principal, la anterior deja de serlo
DO $$
BEGIN
    CALL mantener_ubicacion.adicionar(97102, 97101, 'Carrera 7 #40-10', NULL, 'Bogota', 'Cundinamarca', NULL, FALSE);
    CALL mantener_ubicacion.marcar_principal(97102);
    ASSERT (SELECT es_principal FROM UBICACIONES WHERE id_ubicacion = 97102), 'La ubicacion 97102 no quedo como principal';
    ASSERT NOT (SELECT es_principal FROM UBICACIONES WHERE id_ubicacion = 97101), 'La ubicacion 97101 sigue como principal';
    RAISE NOTICE 'Prueba 2 OK: la ubicacion principal del cliente 97101 paso de la 97101 a la 97102';
END $$;


-- Prueba 3: Mantener proveedor. El proveedor se registra junto con su ubicación
DO $$
BEGIN
    CALL mantener_proveedor.adicionar(97101, 'Proveedor Prueba', '6011110001', NULL,
                                      97103, 'Avenida 30 #12-40', NULL, 'Bogota', 'Cundinamarca', NULL);
    ASSERT (SELECT id_ubicacion FROM PROVEEDORES WHERE id_proveedor = 97101) = 97103, 'El proveedor no quedo con su ubicacion';
    RAISE NOTICE 'Prueba 3 OK: el proveedor 97101 quedo registrado con la ubicacion 97103';
END $$;


-- Prueba 4: Mantener producto. El producto se registra con su tipo y, sin stock, queda Agotado
DO $$
BEGIN
    CALL mantener_producto.adicionar_ropa(97101, 'Chaqueta Prueba', NULL, 180000, 'Pytar', 0, NULL, 'M', 'Hombre', 'Chaqueta', NULL);
    ASSERT (SELECT COUNT(*) FROM ROPA WHERE id_producto = 97101) = 1, 'No quedo registrado como ropa';
    ASSERT (SELECT estado FROM PRODUCTOS WHERE id_producto = 97101) = 'Agotado', 'Sin stock deberia quedar Agotado';
    RAISE NOTICE 'Prueba 4 OK: la chaqueta 97101 quedo registrada como ropa y Agotado';
END $$;


-- Prueba 5: Registrar compra. Al comprar, el stock aumenta y el producto pasa a Disponible
DO $$
BEGIN
    CALL registrar_compra.adicionar(97101, 97101, NULL);
    CALL registrar_compra.adicionar_producto(97101, 97101, 10, 50000);
    ASSERT (SELECT stock FROM PRODUCTOS WHERE id_producto = 97101) = 10, 'El stock no aumento a 10';
    ASSERT (SELECT estado FROM PRODUCTOS WHERE id_producto = 97101) = 'Disponible', 'El producto no paso a Disponible';
    RAISE NOTICE 'Prueba 5 OK: la compra 97101 subio el stock de la chaqueta a 10 y quedo Disponible';
END $$;


-- Prueba 6: Registrar venta. Se entrega en la ubicación principal, descuenta el stock y se completa
DO $$
BEGIN
    CALL registrar_venta.adicionar(97101, 97101, 'Transferencia', 'Domicilio', 'Entregar a Juan Perez en la casa azul', NULL);
    CALL registrar_venta.adicionar_producto(97101, 97101, 4, 80000, 5000);
    CALL registrar_venta.completar(97101);
    ASSERT (SELECT id_ubicacion FROM VENTAS WHERE id_venta = 97101) = 97102, 'No se uso la ubicacion principal';
    ASSERT (SELECT stock FROM PRODUCTOS WHERE id_producto = 97101) = 6, 'El stock no bajo a 6';
    ASSERT (SELECT estado_venta FROM VENTAS WHERE id_venta = 97101) = 'Completada', 'La venta no quedo Completada';
    RAISE NOTICE 'Prueba 6 OK: la venta 97101 se entrega en la ubicacion 97102, dejo el stock en 6 y quedo Completada';
END $$;


-- Prueba 7: Registrar factura. El total se calcula con los productos de la venta: 4 por 80000, menos 5000 de descuento, da 315000
DO $$
BEGIN
    CALL registrar_factura.adicionar_de_venta(97101, 97101, 'GUIA-97101', 'Factura a nombre de Juan Perez');
    ASSERT (SELECT total FROM FACTURAS WHERE id_factura = 97101) = 315000, 'El total no es 315000';
    RAISE NOTICE 'Prueba 7 OK: la factura 97101 quedo Emitida con total %', (SELECT total FROM FACTURAS WHERE id_factura = 97101);
END $$;




-- CO4: ventas del cliente 97101 (debe mostrar la venta 97101 Completada con total 315000)
BEGIN;
SELECT registrar_venta.consultar_ventas_cliente(97101);
FETCH ALL IN cur_ventas_cliente;
COMMIT;

-- CO5: detalle de la venta 97101 (producto, dirección de entrega y factura)
BEGIN;
SELECT registrar_venta.consultar_venta(97101);
FETCH ALL IN cur_venta;
COMMIT;



-- PRUEBAS DE LOS COMPONENTES NUEVOS

-- Prueba 8: Registrar venta. Un pedido completo con dos productos en una sola llamada
DO $$
BEGIN
    CALL registrar_venta.registrar_pedido(97102, 97101, 'Transferencia', 'Domicilio', 'Pedido de prueba', NULL,
                                          ARRAY[12, 13], ARRAY[1, 1], ARRAY[50000, 60000]);
    ASSERT (SELECT COUNT(*) FROM DETALLESDEVENTAS WHERE id_venta = 97102) = 2, 'El pedido no quedo con sus 2 productos';
    RAISE NOTICE 'Prueba 8 OK: el pedido 97102 quedo registrado con sus 2 productos';
END $$;


-- Prueba 10: Mantener cliente. Un cliente que nunca compró pide borrar sus datos: se elimina completo
DO $$
BEGIN
    CALL mantener_cliente.adicionar(97103, 'Cliente De Paso', '3001110003', 'depaso@mail.com', NULL,
                                    97104, 'Calle 3 #3-03', NULL, 'Cali', 'Valle del Cauca', NULL);
    CALL mantener_cliente.suprimir_datos(97103);
    ASSERT NOT EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = 97103), 'El cliente sigue registrado';
    ASSERT NOT EXISTS (SELECT 1 FROM UBICACIONES WHERE id_ubicacion = 97104), 'Su ubicacion sigue registrada';
    RAISE NOTICE 'Prueba 10 OK: el cliente 97103 y su direccion ya no existen';
END $$;


-- Prueba 11: Mantener cliente. Un cliente con ventas pide borrar sus datos: queda anónimo,
-- pero sus ventas y facturas siguen ahí para que la contabilidad cuadre
DO $$
BEGIN
    CALL registrar_venta.completar(97102);
    CALL mantener_cliente.suprimir_datos(97101);
    ASSERT (SELECT nombre FROM CLIENTES WHERE id_cliente = 97101) = 'Cliente anonimo', 'El nombre no se borro';
    ASSERT (SELECT correo IS NULL AND notas IS NULL FROM CLIENTES WHERE id_cliente = 97101), 'Quedo el correo o las notas';
    ASSERT NOT EXISTS (SELECT 1 FROM UBICACIONES WHERE id_cliente = 97101 AND calle <> 'Direccion eliminada'), 'Quedo alguna calle';
    ASSERT (SELECT COUNT(*) FROM VENTAS WHERE id_cliente = 97101) = 2, 'Se perdieron sus ventas';
    ASSERT NOT EXISTS (SELECT 1 FROM VENTAS WHERE id_cliente = 97101 AND observaciones IS NOT NULL), 'Quedaron observaciones en sus ventas';
    ASSERT (SELECT observaciones IS NULL FROM FACTURAS WHERE id_factura = 97101), 'Quedaron observaciones en su factura';
    RAISE NOTICE 'Prueba 11 OK: el cliente 97101 quedo anonimo, sin observaciones, y conserva sus 2 ventas';
END $$;
