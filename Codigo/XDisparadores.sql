--XDisparadores


-- Disparadores, uno por regla
DROP TRIGGER IF EXISTS tg_ubicaciones_01_cliente_retirado ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_02_primera_principal ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_03_no_cambia_de_cliente ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_04_no_modificar_si_usada ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_05_principal_no_se_desmarca ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_06_nueva_principal ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_ubicaciones_07_no_eliminar_principal ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_clientes_01_retirado_congelado ON CLIENTES;
DROP TRIGGER IF EXISTS tg_clientes_02_no_retirar_con_pendientes ON CLIENTES;
DROP TRIGGER IF EXISTS tg_clientes_03_solo_nombre_y_telefono ON CLIENTES;
DROP TRIGGER IF EXISTS tg_proveedores_01_ubicacion_propia ON PROVEEDORES;
DROP TRIGGER IF EXISTS tg_proveedores_02_solo_nombre_y_telefono ON PROVEEDORES;
DROP TRIGGER IF EXISTS tg_productos_01_estado_inicial ON PRODUCTOS;
DROP TRIGGER IF EXISTS tg_productos_02_solo_precio_stock_estado ON PRODUCTOS;
DROP TRIGGER IF EXISTS tg_productos_03_no_agotado_a_mano ON PRODUCTOS;
DROP TRIGGER IF EXISTS tg_productos_04_estado_segun_stock ON PRODUCTOS;
DROP TRIGGER IF EXISTS tg_ropa_01_un_solo_tipo ON ROPA;
DROP TRIGGER IF EXISTS tg_calzado_01_un_solo_tipo ON CALZADO;
DROP TRIGGER IF EXISTS tg_accesorios_01_un_solo_tipo ON ACCESORIOS;
DROP TRIGGER IF EXISTS tg_compras_01_no_eliminar ON COMPRAS;
DROP TRIGGER IF EXISTS tg_compras_02_solo_cancelar ON COMPRAS;
DROP TRIGGER IF EXISTS tg_compras_03_no_cancelar_factura_pagada ON COMPRAS;
DROP TRIGGER IF EXISTS tg_compras_04_anula_factura_emitida ON COMPRAS;
DROP TRIGGER IF EXISTS tg_compras_05_no_cancelar_si_vendidas ON COMPRAS;
DROP TRIGGER IF EXISTS tg_compras_06_retira_stock ON COMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras_01_no_modificar ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras_02_producto_con_tipo ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras_03_compra_no_cancelada ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras_04_compra_sin_factura ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras_05_aumenta_stock ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_ventas_01_cliente_retirado ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_02_ubicacion_principal ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_03_ubicacion_del_cliente ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_04_no_eliminar ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_05_solo_estado ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_06_cambio_estado_valido ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_07_no_cancelar_factura_pagada ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_08_anula_factura_emitida ON VENTAS;
DROP TRIGGER IF EXISTS tg_ventas_09_devuelve_stock ON VENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_01_no_modificar ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_02_producto_con_tipo ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_03_venta_pendiente ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_04_venta_sin_factura ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_05_stock_suficiente ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas_06_descuenta_stock ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_facturas_01_pagada_no_se_elimina ON FACTURAS;
DROP TRIGGER IF EXISTS tg_facturas_02_pagada_no_se_modifica ON FACTURAS;
DROP TRIGGER IF EXISTS tg_facturas_03_anulada_no_se_modifica ON FACTURAS;
DROP TRIGGER IF EXISTS tg_facturas_04_solo_estado ON FACTURAS;
DROP TRIGGER IF EXISTS tg_facturasventa_01_no_separar ON FACTURASVENTA;
DROP TRIGGER IF EXISTS tg_facturasventa_02_no_es_de_compra ON FACTURASVENTA;
DROP TRIGGER IF EXISTS tg_facturasventa_03_venta_facturable ON FACTURASVENTA;
DROP TRIGGER IF EXISTS tg_facturasventa_04_calcula_total ON FACTURASVENTA;
DROP TRIGGER IF EXISTS tg_facturascompra_01_no_separar ON FACTURASCOMPRA;
DROP TRIGGER IF EXISTS tg_facturascompra_02_no_es_de_venta ON FACTURASCOMPRA;
DROP TRIGGER IF EXISTS tg_facturascompra_03_compra_facturable ON FACTURASCOMPRA;
DROP TRIGGER IF EXISTS tg_facturascompra_04_calcula_total ON FACTURASCOMPRA;


-- Funciones de los disparadores, una por regla
DROP FUNCTION IF EXISTS fn_ubicaciones_01_cliente_retirado();
DROP FUNCTION IF EXISTS fn_ubicaciones_02_primera_principal();
DROP FUNCTION IF EXISTS fn_ubicaciones_03_no_cambia_de_cliente();
DROP FUNCTION IF EXISTS fn_ubicaciones_04_no_modificar_si_usada();
DROP FUNCTION IF EXISTS fn_ubicaciones_05_principal_no_se_desmarca();
DROP FUNCTION IF EXISTS fn_ubicaciones_06_nueva_principal();
DROP FUNCTION IF EXISTS fn_ubicaciones_07_no_eliminar_principal();
DROP FUNCTION IF EXISTS fn_clientes_01_retirado_congelado();
DROP FUNCTION IF EXISTS fn_clientes_02_no_retirar_con_pendientes();
DROP FUNCTION IF EXISTS fn_clientes_03_solo_nombre_y_telefono();
DROP FUNCTION IF EXISTS fn_proveedores_01_ubicacion_propia();
DROP FUNCTION IF EXISTS fn_proveedores_02_solo_nombre_y_telefono();
DROP FUNCTION IF EXISTS fn_productos_01_estado_inicial();
DROP FUNCTION IF EXISTS fn_productos_02_solo_precio_stock_estado();
DROP FUNCTION IF EXISTS fn_productos_03_no_agotado_a_mano();
DROP FUNCTION IF EXISTS fn_productos_04_estado_segun_stock();
DROP FUNCTION IF EXISTS fn_subtipos_un_solo_tipo();
DROP FUNCTION IF EXISTS fn_compras_01_no_eliminar();
DROP FUNCTION IF EXISTS fn_compras_02_solo_cancelar();
DROP FUNCTION IF EXISTS fn_compras_03_no_cancelar_factura_pagada();
DROP FUNCTION IF EXISTS fn_compras_04_anula_factura_emitida();
DROP FUNCTION IF EXISTS fn_compras_05_no_cancelar_si_vendidas();
DROP FUNCTION IF EXISTS fn_compras_06_retira_stock();
DROP FUNCTION IF EXISTS fn_detallesdecompras_01_no_modificar();
DROP FUNCTION IF EXISTS fn_detalles_producto_con_tipo();
DROP FUNCTION IF EXISTS fn_detallesdecompras_03_compra_no_cancelada();
DROP FUNCTION IF EXISTS fn_detallesdecompras_04_compra_sin_factura();
DROP FUNCTION IF EXISTS fn_detallesdecompras_05_aumenta_stock();
DROP FUNCTION IF EXISTS fn_ventas_01_cliente_retirado();
DROP FUNCTION IF EXISTS fn_ventas_02_ubicacion_principal();
DROP FUNCTION IF EXISTS fn_ventas_03_ubicacion_del_cliente();
DROP FUNCTION IF EXISTS fn_ventas_04_no_eliminar();
DROP FUNCTION IF EXISTS fn_ventas_05_solo_estado();
DROP FUNCTION IF EXISTS fn_ventas_06_cambio_estado_valido();
DROP FUNCTION IF EXISTS fn_ventas_07_no_cancelar_factura_pagada();
DROP FUNCTION IF EXISTS fn_ventas_08_anula_factura_emitida();
DROP FUNCTION IF EXISTS fn_ventas_09_devuelve_stock();
DROP FUNCTION IF EXISTS fn_detallesdeventas_01_no_modificar();
DROP FUNCTION IF EXISTS fn_detallesdeventas_03_venta_pendiente();
DROP FUNCTION IF EXISTS fn_detallesdeventas_04_venta_sin_factura();
DROP FUNCTION IF EXISTS fn_detallesdeventas_05_stock_suficiente();
DROP FUNCTION IF EXISTS fn_detallesdeventas_06_descuenta_stock();
DROP FUNCTION IF EXISTS fn_factura_borra_observaciones_de_retirado(FACTURAS, FACTURAS);
DROP FUNCTION IF EXISTS fn_facturas_01_pagada_no_se_elimina();
DROP FUNCTION IF EXISTS fn_facturas_02_pagada_no_se_modifica();
DROP FUNCTION IF EXISTS fn_facturas_03_anulada_no_se_modifica();
DROP FUNCTION IF EXISTS fn_facturas_04_solo_estado();
DROP FUNCTION IF EXISTS fn_facturasventa_01_no_separar();
DROP FUNCTION IF EXISTS fn_facturasventa_02_no_es_de_compra();
DROP FUNCTION IF EXISTS fn_facturasventa_03_venta_facturable();
DROP FUNCTION IF EXISTS fn_facturasventa_04_calcula_total();
DROP FUNCTION IF EXISTS fn_facturascompra_01_no_separar();
DROP FUNCTION IF EXISTS fn_facturascompra_02_no_es_de_venta();
DROP FUNCTION IF EXISTS fn_facturascompra_03_compra_facturable();
DROP FUNCTION IF EXISTS fn_facturascompra_04_calcula_total();


--XDisparadores antes 


DROP TRIGGER IF EXISTS tg_ubicaciones ON UBICACIONES;
DROP TRIGGER IF EXISTS tg_clientes ON CLIENTES;
DROP TRIGGER IF EXISTS tg_proveedores ON PROVEEDORES;
DROP TRIGGER IF EXISTS tg_productos ON PRODUCTOS;
DROP TRIGGER IF EXISTS tg_ropa ON ROPA;
DROP TRIGGER IF EXISTS tg_calzado ON CALZADO;
DROP TRIGGER IF EXISTS tg_accesorios ON ACCESORIOS;
DROP TRIGGER IF EXISTS tg_compras ON COMPRAS;
DROP TRIGGER IF EXISTS tg_detallesdecompras ON DETALLESDECOMPRAS;
DROP TRIGGER IF EXISTS tg_ventas ON VENTAS;
DROP TRIGGER IF EXISTS tg_detallesdeventas ON DETALLESDEVENTAS;
DROP TRIGGER IF EXISTS tg_facturas ON FACTURAS;
DROP TRIGGER IF EXISTS tg_facturasventa ON FACTURASVENTA;
DROP TRIGGER IF EXISTS tg_facturascompra ON FACTURASCOMPRA;



DROP FUNCTION IF EXISTS fn_ubicaciones();
DROP FUNCTION IF EXISTS fn_clientes();
DROP FUNCTION IF EXISTS fn_proveedores();
DROP FUNCTION IF EXISTS fn_productos();
DROP FUNCTION IF EXISTS fn_subtipos();
DROP FUNCTION IF EXISTS fn_compras();
DROP FUNCTION IF EXISTS fn_detallesdecompras();
DROP FUNCTION IF EXISTS fn_ventas();
DROP FUNCTION IF EXISTS fn_detallesdeventas();
DROP FUNCTION IF EXISTS fn_facturas();
DROP FUNCTION IF EXISTS fn_facturasventa();
DROP FUNCTION IF EXISTS fn_facturascompra();