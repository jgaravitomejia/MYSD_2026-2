--SeguridadOK


-- Vendedor: registra un cliente, le hace una venta y consulta como va
SET ROLE vendedor;
CALL mantener_cliente.adicionar(97301, 'Cliente Seguridad', '3003330001', NULL, NULL,
                                97301, 'Calle 1 #1-01', NULL, 'Bogota', 'Cundinamarca', NULL);
CALL registrar_venta.adicionar(97301, 97301, 'Efectivo', 'Domicilio', NULL, NULL);
CALL registrar_venta.adicionar_producto(97301, 12, 1, 50000, NULL);
-- Otro cliente que nunca compro; despues pide que le borren sus datos
CALL mantener_cliente.adicionar(97302, 'Cliente Sin Compras', '3003330002', NULL, NULL, 97302, 'Calle 2 #2-02', NULL, 'Bogota', 'Cundinamarca', NULL);
-- Para mostrarle productos al cliente, el vendedor abre el catalogo con fotos
DO $$
BEGIN
    ASSERT (SELECT LENGTH(pagina) > 1000 FROM VW_CATALOGO_HTML), 'El vendedor no pudo abrir el catalogo';
    RAISE NOTICE 'Seguridad OK: el vendedor abrio el catalogo con fotos';
END $$;

BEGIN;
SELECT registrar_venta.consultar_venta(97301);
FETCH ALL IN cur_venta;
COMMIT;
RESET ROLE;


-- Encargado de inventario: registra un producto y lo compra
SET ROLE encargado_inventario;
CALL mantener_producto.adicionar_calzado(97301, 'Bota Seguridad', NULL, 200000, 'Pytar', 0, NULL, 40, 'Hombre', 'Bota', NULL);
CALL registrar_compra.adicionar(97301, 1, NULL);
CALL registrar_compra.adicionar_producto(97301, 97301, 5, 120000);
RESET ROLE;


-- Administrador: factura la venta del vendedor, consulta un proveedor y retira los datos de un cliente
SET ROLE administrador;
CALL registrar_factura.adicionar_de_venta(97301, 97301, NULL, NULL);
BEGIN;
SELECT mantener_proveedor.consultar(1);
FETCH ALL IN cur_proveedor;
COMMIT;
CALL mantener_cliente.suprimir_datos(97302);
DO $$
BEGIN
    ASSERT NOT EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = 97302), 'El cliente sigue registrado';
    RAISE NOTICE 'Seguridad OK: el administrador retiro los datos del cliente 97302';
END $$;
RESET ROLE;