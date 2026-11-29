--Índices

-- Las 5 consultas gerenciales filtran las ventas por rango de fechas
CREATE INDEX IX_VENTAS_FECHA ON VENTAS (fecha_venta);

-- CO4 y CG5 buscan las ventas de un cliente; también sirve cuando se elimina un cliente
CREATE INDEX IX_VENTAS_CLIENTE ON VENTAS (id_cliente);

-- Antes de modificar una ubicación se revisa si ya se uso en alguna venta
CREATE INDEX IX_VENTAS_UBICACION ON VENTAS (id_ubicacion);

-- Al guardar ubicaciones y ventas se busca la ubicación principal del cliente, CG5 también la usa
CREATE INDEX IX_UBICACIONES_CLIENTE ON UBICACIONES (id_cliente);

-- Los productos vendidos se identifican primero por la venta
CREATE INDEX IX_DETALLESDEVENTAS_PRODUCTO ON DETALLESDEVENTAS (id_producto);

-- Igual que el anterior 
CREATE INDEX IX_DETALLESDECOMPRAS_PRODUCTO ON DETALLESDECOMPRAS (id_producto);

-- CO1 y CO2 buscan las compras de un proveedor
CREATE INDEX IX_COMPRAS_PROVEEDOR ON COMPRAS (id_proveedor);