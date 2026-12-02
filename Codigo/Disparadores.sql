-- Disparadores
-- Un disparador por cada regla: cada regla tiene su propia funcion (fn_) y su propio disparador (tg_).
-- Nombres: <fn|tg>_<tabla>_<NN>_<regla> Cuando una tabla tiene varios disparadores BEFORE para el mismo evento,
-- postgre los ejecuta en orden alfabetico, por eso el NN marca el orden en que se revisan las reglas.

-- UBICACIONES. Mantener ubicacion

-- Adicionar
-- tg.restringe: a un cliente a un cliente que pidio borrar su informacion no se le registra direcciones nuevas
CREATE OR REPLACE FUNCTION fn_ubicaciones_01_cliente_retirado()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.id_cliente IS NOT NULL
       AND EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = NEW.id_cliente AND fecha_retiro IS NOT NULL) THEN
        RAISE EXCEPTION USING MESSAGE = 'Este cliente ya pidio borrar su informacion; no se le pueden registrar ubicaciones.',
        ERRCODE = 'A0035';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_01_cliente_retirado
    BEFORE INSERT ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_01_cliente_retirado();


-- tg.automatiza:la primera ubicacion de un cliente queda como principal
-- si ya tiene y la nueva llega como principal la anterior deja de serlo
CREATE OR REPLACE FUNCTION fn_ubicaciones_02_primera_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.id_cliente IS NOT NULL THEN
        IF NOT EXISTS (SELECT 1 FROM UBICACIONES WHERE id_cliente = NEW.id_cliente) THEN
            NEW.es_principal := TRUE;
        ELSIF NEW.es_principal THEN
            UPDATE UBICACIONES
                SET es_principal = FALSE
                WHERE id_cliente = NEW.id_cliente AND es_principal;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_02_primera_principal
    BEFORE INSERT ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_02_primera_principal();


-- Modificar
-- tg.restringe: una ubicacion no puede pasar a ser de otro cliente
CREATE OR REPLACE FUNCTION fn_ubicaciones_03_no_cambia_de_cliente()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.id_cliente IS DISTINCT FROM OLD.id_cliente THEN
        RAISE EXCEPTION USING MESSAGE = 'Una ubicacion no puede cambiar de cliente.',
        ERRCODE = 'A0001';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_03_no_cambia_de_cliente
    BEFORE UPDATE ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_03_no_cambia_de_cliente();

-- tg.restringe: no pueden modificarse los datos de una ubicacion que ya se uso en una venta 
-- cuando el cliente pide borra su informacion, ahi si se borra la calle aunque la direccion ya se haya usado,
-- porque su derecho a que la borremos pesa mas que el historial
CREATE OR REPLACE FUNCTION fn_ubicaciones_04_no_modificar_si_usada()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.calle, NEW.barrio, NEW.ciudad, NEW.departamento, NEW.codigo_postal)
       IS DISTINCT FROM (OLD.calle, OLD.barrio, OLD.ciudad, OLD.departamento, OLD.codigo_postal)
       AND EXISTS (SELECT 1 FROM VENTAS WHERE id_ubicacion = OLD.id_ubicacion)
       AND NOT EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = OLD.id_cliente AND fecha_retiro IS NOT NULL) THEN
        RAISE EXCEPTION USING MESSAGE = 'No se pueden modificar los datos de una ubicacion que ya se uso en una venta.',
        ERRCODE = 'A0002';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_04_no_modificar_si_usada
    BEFORE UPDATE ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_04_no_modificar_si_usada();

-- tg.restringe: la principalno se desmarca directamente, se marca otra como principal.
-- solo si el cambio lo pidio una persona y no la DB
CREATE OR REPLACE FUNCTION fn_ubicaciones_05_principal_no_se_desmarca()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.es_principal AND NOT NEW.es_principal AND pg_trigger_depth() = 1 THEN
        RAISE EXCEPTION USING MESSAGE = 'Para cambiar la ubicacion principal se debe marcar otra ubicacion como principal.',
        ERRCODE = 'A0003';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_05_principal_no_se_desmarca
    BEFORE UPDATE ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_05_principal_no_se_desmarca();

-- tg.automatiza: al marcar una ubicacion como principal, la anterior deja de serlo
CREATE OR REPLACE FUNCTION fn_ubicaciones_06_nueva_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.es_principal AND NOT OLD.es_principal THEN
        UPDATE UBICACIONES
            SET es_principal = FALSE
            WHERE id_cliente = NEW.id_cliente
              AND id_ubicacion <> NEW.id_ubicacion
              AND es_principal;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_06_nueva_principal
    BEFORE UPDATE ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_06_nueva_principal();


-- Eliminar
-- tg.restringe: no se puede eliminar la ubicacion principal del cliente 
-- Si lo que esta eliminando es el cliente completo, sus direcciones se van con el y eso si se permite
CREATE OR REPLACE FUNCTION fn_ubicaciones_07_no_eliminar_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.es_principal AND EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = OLD.id_cliente) THEN
        RAISE EXCEPTION USING MESSAGE = 'No se puede eliminar la ubicacion principal del cliente.',
        ERRCODE = 'A0004';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ubicaciones_07_no_eliminar_principal
    BEFORE DELETE ON UBICACIONES
    FOR EACH ROW
    EXECUTE FUNCTION fn_ubicaciones_07_no_eliminar_principal();



-- CLIENTES

-- Modificar
-- tg.restringe: si el cliente ya pidio borrar su informacion, su registro queda congelado.
-- Lo que queda de el es solo lo necesario para que las ventas y facturas viejas sigan cuadrando 
CREATE OR REPLACE FUNCTION fn_clientes_01_retirado_congelado()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.fecha_retiro IS NOT NULL THEN
        RAISE EXCEPTION USING MESSAGE = 'Este cliente ya pidio borrar su informacion; su registro no se puede modificar.',
        ERRCODE = 'A0034';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_clientes_01_retirado_congelado
    BEFORE UPDATE ON CLIENTES
    FOR EACH ROW
    EXECUTE FUNCTION fn_clientes_01_retirado_congelado();

-- tg.restringe: no se le pueden borrar los datos a alguien con pedidos pendientes, 
-- porque todavia necesitamos su telefono y direccion para entregar el pedido.
-- Primero ser completan o se cancelan
CREATE OR REPLACE FUNCTION fn_clientes_02_no_retirar_con_pendientes()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.fecha_retiro IS NOT NULL
       AND EXISTS (SELECT 1 FROM VENTAS WHERE id_cliente = OLD.id_cliente AND estado_venta = 'Pendiente') THEN
        RAISE EXCEPTION USING MESSAGE = 'El cliente tiene pedidos pendientes; hay que completarlos o cancelarlos antes de borrar su informacion.',
        ERRCODE = 'A0037';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_clientes_02_no_retirar_con_pendientes
    BEFORE UPDATE ON CLIENTES
    FOR EACH ROW
    EXECUTE FUNCTION fn_clientes_02_no_retirar_con_pendientes();

-- tg.restringe: del cliente solo se puede modificar el nombre y el telefono.
-- Cuando el cliente pide que borremos su informacion (fecha_retiro con valor), es el unico caso en que 
-- se puede tocar el correo y las notas, porque se vacian. El id y la fecha de no cambian
CREATE OR REPLACE FUNCTION fn_clientes_03_solo_nombre_y_telefono()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.fecha_retiro IS NOT NULL THEN
        IF (NEW.id_cliente, NEW.fecha_registro) IS DISTINCT FROM (OLD.id_cliente, OLD.fecha_registro) THEN
            RAISE EXCEPTION USING MESSAGE = 'Del cliente solo se pueden modificar el nombre y el telefono.',
            ERRCODE = 'A0005';
        END IF;
    ELSIF (NEW.id_cliente, NEW.correo, NEW.fecha_registro, NEW.notas)
          IS DISTINCT FROM (OLD.id_cliente, OLD.correo, OLD.fecha_registro, OLD.notas) THEN
        RAISE EXCEPTION USING MESSAGE = 'Del cliente solo se pueden modificar el nombre y el telefono.',
        ERRCODE = 'A0005';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_clientes_03_solo_nombre_y_telefono
    BEFORE UPDATE ON CLIENTES
    FOR EACH ROW
    EXECUTE FUNCTION fn_clientes_03_solo_nombre_y_telefono();



-- PROVEEDORES
-- Al adicionar, la fecha de registro la pone la base sola y el correo repetido lo frena la regla de correo único.
-- Un proveedor al que ya se le compró no se puede eliminar.

-- Adicionar
-- tg.restringe: la dirección de un proveedor tiene que ser suya, no la de un cliente.
CREATE OR REPLACE FUNCTION fn_proveedores_01_ubicacion_propia()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.id_ubicacion IS NOT NULL
       AND EXISTS (SELECT 1 FROM UBICACIONES
                   WHERE id_ubicacion = NEW.id_ubicacion AND id_cliente IS NOT NULL) THEN
        RAISE EXCEPTION USING MESSAGE = 'La ubicacion del proveedor no puede ser la de un cliente.',
        ERRCODE = 'A0033';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_proveedores_01_ubicacion_propia
    BEFORE INSERT ON PROVEEDORES
    FOR EACH ROW
    EXECUTE FUNCTION fn_proveedores_01_ubicacion_propia();


-- Modificar
-- tg.restringe: del proveedor solo se pueden modificar el nombre y el teléfono.
-- Si se elimina la dirección del proveedor, la base lo deja sin dirección, y eso sí se permite
CREATE OR REPLACE FUNCTION fn_proveedores_02_solo_nombre_y_telefono()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.id_proveedor, NEW.correo, NEW.fecha_registro)
       IS DISTINCT FROM (OLD.id_proveedor, OLD.correo, OLD.fecha_registro)
       OR (NEW.id_ubicacion IS DISTINCT FROM OLD.id_ubicacion AND pg_trigger_depth() = 1) THEN
        RAISE EXCEPTION USING MESSAGE = 'Del proveedor solo se pueden modificar el nombre y el telefono.',
        ERRCODE = 'A0006';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_proveedores_02_solo_nombre_y_telefono
    BEFORE UPDATE ON PROVEEDORES
    FOR EACH ROW
    EXECUTE FUNCTION fn_proveedores_02_solo_nombre_y_telefono();


-- PRODUCTOS. Mantener producto
-- Un producto que ya se compró o se vendió no se puede eliminar, si nunca se movió,
-- se elimina junto con su parte de ropa, calzado o accesorio.

-- Adicionar
-- tg.automatiza: el estado se asigna segun el stock (la fecha de ingreso la pone la base sola)
CREATE OR REPLACE FUNCTION fn_productos_01_estado_inicial()
RETURNS TRIGGER AS $$
BEGIN
    NEW.estado := CASE WHEN NEW.stock > 0 THEN 'Disponible' ELSE 'Agotado' END;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_productos_01_estado_inicial
    BEFORE INSERT ON PRODUCTOS
    FOR EACH ROW
    EXECUTE FUNCTION fn_productos_01_estado_inicial();


-- Modificar
-- tg.restringe: del producto solo se pueden modificar el precio de referencia, el stock, el estado y la imagen
CREATE OR REPLACE FUNCTION fn_productos_02_solo_precio_stock_estado()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.id_producto, NEW.nombre, NEW.descripcion, NEW.marca, NEW.fecha_ingreso, NEW.imagen_url)
       IS DISTINCT FROM (OLD.id_producto, OLD.nombre, OLD.descripcion, OLD.marca, OLD.fecha_ingreso, OLD.imagen_url) THEN
        RAISE EXCEPTION USING MESSAGE = 'Del producto solo se pueden modificar el precio de referencia, el stock, el estado y la imagen.',
                ERRCODE = 'A0007';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_productos_02_solo_precio_stock_estado
    BEFORE UPDATE ON PRODUCTOS
    FOR EACH ROW
    EXECUTE FUNCTION fn_productos_02_solo_precio_stock_estado();


-- tg.restringe: una persona puede cambiar el estado, pero nunca a Agotado, porque ese lo pone la DB sola cuando el stock llega a cero.
CREATE OR REPLACE FUNCTION fn_productos_03_no_agotado_a_mano()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estado IS DISTINCT FROM OLD.estado AND pg_trigger_depth() = 1 THEN
        IF NEW.estado = 'Agotado' OR NEW.stock = 0 THEN
            RAISE EXCEPTION USING MESSAGE = 'El estado Agotado lo pone la base de datos sola, una persona solo puede elegir Disponible, Reservado o Descontinuado y con unidades en stock.',
            ERRCODE = 'A0025';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_productos_03_no_agotado_a_mano
    BEFORE UPDATE ON PRODUCTOS
    FOR EACH ROW
    EXECUTE FUNCTION fn_productos_03_no_agotado_a_mano();


-- tg.automatiza: Un producto sin unidades queda 'Agotado' y con unidades no puede seguir 'Agotado'.
-- Aplica a cualquier cambio de stock: el del usuario y el que hacen compras, ventas y cancelaciones
CREATE OR REPLACE FUNCTION fn_productos_04_estado_segun_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.stock = 0 THEN
        NEW.estado := 'Agotado';
    ELSIF NEW.estado = 'Agotado' THEN
        NEW.estado := 'Disponible';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_productos_04_estado_segun_stock
    BEFORE UPDATE ON PRODUCTOS
    FOR EACH ROW
    EXECUTE FUNCTION fn_productos_04_estado_segun_stock();


-- ROPA, CALZADO, ACCESORIOS. Mantener producto
-- La misma regla sirve para las tres tablas; la base nos dice en cuál de ellas se está registrando

-- Adicionar
-- tg.restringe: un producto es ropa, calzado o accesorio, solo uno de los tres
CREATE OR REPLACE FUNCTION fn_subtipos_un_solo_tipo()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_TABLE_NAME <> 'ropa'       AND EXISTS (SELECT 1 FROM ROPA       WHERE id_producto = NEW.id_producto))
    OR (TG_TABLE_NAME <> 'calzado'    AND EXISTS (SELECT 1 FROM CALZADO    WHERE id_producto = NEW.id_producto))
    OR (TG_TABLE_NAME <> 'accesorios' AND EXISTS (SELECT 1 FROM ACCESORIOS WHERE id_producto = NEW.id_producto)) THEN
        RAISE EXCEPTION USING MESSAGE = 'El producto ya esta registrado con otro tipo (ropa, calzado o accesorio).',
        ERRCODE = 'A0008';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ropa_01_un_solo_tipo
    BEFORE INSERT ON ROPA
    FOR EACH ROW
    EXECUTE FUNCTION fn_subtipos_un_solo_tipo();

CREATE OR REPLACE TRIGGER tg_calzado_01_un_solo_tipo
    BEFORE INSERT ON CALZADO
    FOR EACH ROW
    EXECUTE FUNCTION fn_subtipos_un_solo_tipo();

CREATE OR REPLACE TRIGGER tg_accesorios_01_un_solo_tipo
    BEFORE INSERT ON ACCESORIOS
    FOR EACH ROW
    EXECUTE FUNCTION fn_subtipos_un_solo_tipo();



-- COMPRAS 
-- Al adicionar, la fecha y el estado Recibida los pone la base sola, y el proveedor tiene que existir

-- Eliminar 
-- tg.restringe: las compras no se eliminan, se cancelan
CREATE OR REPLACE FUNCTION fn_compras_01_no_eliminar()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION USING MESSAGE = 'Las compras no se pueden eliminar, se deben cancelar.',
    ERRCODE = 'A0011';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_01_no_eliminar
    BEFORE DELETE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_01_no_eliminar();

-- Modificar
-- tg.restringe: la unica modificacion permitida es cancelar la compra
CREATE OR REPLACE FUNCTION fn_compras_02_solo_cancelar()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.id_compra, NEW.fecha_compra, NEW.observacion, NEW.id_proveedor)
       IS DISTINCT FROM (OLD.id_compra, OLD.fecha_compra, OLD.observacion, OLD.id_proveedor)
       OR (OLD.estado_compra = 'Cancelada' AND NEW.estado_compra <> 'Cancelada') THEN
        RAISE EXCEPTION USING MESSAGE = 'La unica modificacion permitida de una compra es cancelarla.',
        ERRCODE = 'A0009';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_02_solo_cancelar
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_02_solo_cancelar();

-- tg.restringe: si la compra ya tiene una factura pagada, no se puede cancelar
CREATE OR REPLACE FUNCTION fn_compras_03_no_cancelar_factura_pagada()
RETURNS TRIGGER AS $$
DECLARE v_estado_factura VARCHAR(20);   -- estado de la factura de la compra, si tiene
BEGIN
    IF NEW.estado_compra = 'Cancelada' AND OLD.estado_compra <> 'Cancelada' THEN
        SELECT f.estado_factura INTO v_estado_factura
            FROM FACTURASCOMPRA fc JOIN FACTURAS f ON f.id_factura = fc.id_factura
            WHERE fc.id_compra = NEW.id_compra;

        IF v_estado_factura = 'Pagada' THEN
            RAISE EXCEPTION USING MESSAGE = 'No se puede cancelar una compra cuya factura ya esta pagada.',
            ERRCODE = 'A0029';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_03_no_cancelar_factura_pagada
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_03_no_cancelar_factura_pagada();

-- tg.automatiza: si la factura apenas estaba 'Emitida', se anula junto con la compra,
-- asi no queda una factura viva de algo que se cancelo
CREATE OR REPLACE FUNCTION fn_compras_04_anula_factura_emitida()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estado_compra = 'Cancelada' AND OLD.estado_compra <> 'Cancelada' THEN
        UPDATE FACTURAS SET estado_factura = 'Anulada'
            WHERE estado_factura = 'Emitida'
              AND id_factura = (SELECT id_factura FROM FACTURASCOMPRA WHERE id_compra = NEW.id_compra);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_04_anula_factura_emitida
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_04_anula_factura_emitida();

-- tg.restringe: no se puede cancelar si esas unidades ya fueron vendidas.
-- El FOR recorre uno a uno los productos de la compra
CREATE OR REPLACE FUNCTION fn_compras_05_no_cancelar_si_vendidas()
RETURNS TRIGGER AS $$
DECLARE v_detalle RECORD;
        v_stock INTEGER;
BEGIN
    IF NEW.estado_compra = 'Cancelada' AND OLD.estado_compra <> 'Cancelada' THEN
        FOR v_detalle IN SELECT id_producto, cantidad FROM DETALLESDECOMPRAS WHERE id_compra = NEW.id_compra
        LOOP
            SELECT stock INTO v_stock FROM PRODUCTOS WHERE id_producto = v_detalle.id_producto FOR UPDATE;
            IF v_stock < v_detalle.cantidad THEN
                RAISE EXCEPTION USING MESSAGE = 'No se puede cancelar la compra porque sus unidades ya fueron vendidas.',
                ERRCODE = 'A0010';
            END IF;
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_05_no_cancelar_si_vendidas
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_05_no_cancelar_si_vendidas();


-- tg.automatiza: al cancelarla se retiran del stock las unidades que había ingresado.
-- El FOR recorre uno a uno los productos de la compra
CREATE OR REPLACE FUNCTION fn_compras_06_retira_stock()
RETURNS TRIGGER AS $$
DECLARE v_detalle RECORD;
BEGIN
    IF NEW.estado_compra = 'Cancelada' AND OLD.estado_compra <> 'Cancelada' THEN
        FOR v_detalle IN SELECT id_producto, cantidad FROM DETALLESDECOMPRAS WHERE id_compra = NEW.id_compra
        LOOP
            UPDATE PRODUCTOS
                SET stock = stock - v_detalle.cantidad
                WHERE id_producto = v_detalle.id_producto;
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_compras_06_retira_stock
    BEFORE UPDATE ON COMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_compras_06_retira_stock();


-- DETALLESDECOMPRAS
-- Que un producto aparezca una sola vez en la compra y que la cantidad. Que el precio sean mayores
-- a cero ya lo cuidan las reglas de la tabla.

-- Modificar y eliminar
-- tg.restringe: los productos de una compra no se cambian ni se quitan; la compra se cancela
CREATE OR REPLACE FUNCTION fn_detallesdecompras_01_no_modificar()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION USING MESSAGE = 'La unica modificacion permitida de una compra es cancelarla.',
    ERRCODE = 'A0009';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdecompras_01_no_modificar
    BEFORE UPDATE OR DELETE ON DETALLESDECOMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdecompras_01_no_modificar();


-- Adicionar
-- tg.restringe: el producto debe estar registrado como ropa, calzado o accesorio.
-- La misma regla sirve para los productos de una compra y los de una venta
CREATE OR REPLACE FUNCTION fn_detalles_producto_con_tipo()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM ROPA       WHERE id_producto = NEW.id_producto)
       AND NOT EXISTS (SELECT 1 FROM CALZADO    WHERE id_producto = NEW.id_producto)
       AND NOT EXISTS (SELECT 1 FROM ACCESORIOS WHERE id_producto = NEW.id_producto) THEN
        RAISE EXCEPTION USING MESSAGE = 'El producto no tiene tipo registrado (ropa, calzado o accesorio).',
        ERRCODE = 'A0012';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdecompras_02_producto_con_tipo
    BEFORE INSERT ON DETALLESDECOMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detalles_producto_con_tipo();


-- tg.restringe: no se pueden agregar productos a una compra cancelada
CREATE OR REPLACE FUNCTION fn_detallesdecompras_03_compra_no_cancelada()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT estado_compra FROM COMPRAS WHERE id_compra = NEW.id_compra) = 'Cancelada' THEN
        RAISE EXCEPTION USING MESSAGE = 'No se pueden agregar productos a una compra cancelada.',
        ERRCODE = 'A0013';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdecompras_03_compra_no_cancelada
    BEFORE INSERT ON DETALLESDECOMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdecompras_03_compra_no_cancelada();


-- tg.restringe: una vez la compra tiene factura, ya no se le agregan productos.
-- El total de la factura se calcula una sola vez, al crearla si después entraran más
-- productos, la factura quedaría cobrando menos de lo que realmente se compró.
CREATE OR REPLACE FUNCTION fn_detallesdecompras_04_compra_sin_factura()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM FACTURASCOMPRA WHERE id_compra = NEW.id_compra) THEN
        RAISE EXCEPTION USING MESSAGE = 'No se pueden agregar productos a una compra que ya tiene factura.',
        ERRCODE = 'A0027';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdecompras_04_compra_sin_factura
    BEFORE INSERT ON DETALLESDECOMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdecompras_04_compra_sin_factura();


-- tg.automatiza: el stock del producto aumenta con lo comprado
-- (si estaba Agotado, pasa solo a Disponible)
CREATE OR REPLACE FUNCTION fn_detallesdecompras_05_aumenta_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE PRODUCTOS
        SET stock = stock + NEW.cantidad
        WHERE id_producto = NEW.id_producto;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdecompras_05_aumenta_stock
    BEFORE INSERT ON DETALLESDECOMPRAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdecompras_05_aumenta_stock();



-- VENTAS
-- Al adicionar, la fecha y el estado Pendiente los pone la base sola, el cliente tiene que existir y
-- el método de pago y el medio de entrega deben ser de los permitidos.

-- Adicionar
-- tg.restringe: a un cliente que pidió borrar su información ya no se le vende,
-- porque no tenemos cómo contactarlo ni a dónde enviarle el pedido
CREATE OR REPLACE FUNCTION fn_ventas_01_cliente_retirado()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = NEW.id_cliente AND fecha_retiro IS NOT NULL) THEN
        RAISE EXCEPTION USING MESSAGE = 'Este cliente ya pidio borrar su informacion y no se le pueden registrar ventas.',
        ERRCODE = 'A0036';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_01_cliente_retirado
    BEFORE INSERT ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_01_cliente_retirado();


-- tg.automatiza: si no se indica la ubicación de entrega, se usa la principal del cliente
CREATE OR REPLACE FUNCTION fn_ventas_02_ubicacion_principal()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.id_ubicacion IS NULL THEN
        SELECT id_ubicacion INTO NEW.id_ubicacion
            FROM UBICACIONES
            WHERE id_cliente = NEW.id_cliente AND es_principal;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_02_ubicacion_principal
    BEFORE INSERT ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_02_ubicacion_principal();


-- tg.restringe: la ubicación de entrega debe ser una de las ubicaciones del cliente
CREATE OR REPLACE FUNCTION fn_ventas_03_ubicacion_del_cliente()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM UBICACIONES
                   WHERE id_ubicacion = NEW.id_ubicacion AND id_cliente = NEW.id_cliente) THEN
        RAISE EXCEPTION USING MESSAGE = 'La ubicacion de entrega debe ser una de las ubicaciones del cliente.',
        ERRCODE = 'A0014';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_03_ubicacion_del_cliente
    BEFORE INSERT ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_03_ubicacion_del_cliente();


-- Eliminar
-- tg.restringe: las ventas no se eliminan, se cancelan
CREATE OR REPLACE FUNCTION fn_ventas_04_no_eliminar()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION USING MESSAGE = 'Las ventas no se pueden eliminar, se deben cancelar.',
    ERRCODE = 'A0017';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_04_no_eliminar
    BEFORE DELETE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_04_no_eliminar();


-- Modificar
-- tg.restringe: de la venta solo se puede modificar el estado
CREATE OR REPLACE FUNCTION fn_ventas_05_solo_estado()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.id_venta, NEW.fecha_venta, NEW.metodo_pago, NEW.medio_entrega, NEW.id_cliente, NEW.id_ubicacion)
       IS DISTINCT FROM (OLD.id_venta, OLD.fecha_venta, OLD.metodo_pago, OLD.medio_entrega, OLD.id_cliente, OLD.id_ubicacion)
       OR (NEW.observaciones IS DISTINCT FROM OLD.observaciones
           AND NOT (NEW.observaciones IS NULL
                    AND EXISTS (SELECT 1 FROM CLIENTES WHERE id_cliente = OLD.id_cliente AND fecha_retiro IS NOT NULL))) THEN
        RAISE EXCEPTION USING MESSAGE = 'De la venta solo se puede modificar el estado.',
        ERRCODE = 'A0015';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_05_solo_estado
    BEFORE UPDATE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_05_solo_estado();


-- tg.restringe: el estado solo pasa de 'Pendiente' a 'Completada'
-- y de 'Pendiente' o 'Completada' a 'Cancelada'; una venta cancelada no cambia
CREATE OR REPLACE FUNCTION fn_ventas_06_cambio_estado_valido()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estado_venta <> OLD.estado_venta AND NOT (
           (OLD.estado_venta = 'Pendiente'  AND NEW.estado_venta IN ('Completada', 'Cancelada'))
        OR (OLD.estado_venta = 'Completada' AND NEW.estado_venta = 'Cancelada')) THEN
        RAISE EXCEPTION USING MESSAGE = 'Cambio de estado de venta no permitido.',
        ERRCODE = 'A0016';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_06_cambio_estado_valido
    BEFORE UPDATE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_06_cambio_estado_valido();


-- tg.restringe: si el cliente ya pagó la factura, la venta no se puede cancelar.
-- Si hay que devolver plata, eso se maneja aparte antes de cancelar.
CREATE OR REPLACE FUNCTION fn_ventas_07_no_cancelar_factura_pagada()
RETURNS TRIGGER AS $$
DECLARE v_estado_factura VARCHAR(20);   -- estado de la factura de la venta, si tiene
BEGIN
    IF NEW.estado_venta = 'Cancelada' AND OLD.estado_venta <> 'Cancelada' THEN
        SELECT f.estado_factura INTO v_estado_factura
            FROM FACTURASVENTA fv JOIN FACTURAS f ON f.id_factura = fv.id_factura
            WHERE fv.id_venta = NEW.id_venta;

        IF v_estado_factura = 'Pagada' THEN
            RAISE EXCEPTION USING MESSAGE = 'No se puede cancelar una venta cuya factura ya esta pagada.',
            ERRCODE = 'A0028';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_07_no_cancelar_factura_pagada
    BEFORE UPDATE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_07_no_cancelar_factura_pagada();


-- tg.automatiza: si la factura apenas estaba 'Emitida', se anula junto con la venta
CREATE OR REPLACE FUNCTION fn_ventas_08_anula_factura_emitida()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.estado_venta = 'Cancelada' AND OLD.estado_venta <> 'Cancelada' THEN
        UPDATE FACTURAS SET estado_factura = 'Anulada'
            WHERE estado_factura = 'Emitida'
              AND id_factura = (SELECT id_factura FROM FACTURASVENTA WHERE id_venta = NEW.id_venta);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_08_anula_factura_emitida
    BEFORE UPDATE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_08_anula_factura_emitida();


-- tg.automatiza: al cancelarla, las unidades vendidas vuelven al stock.
-- El FOR recorre uno a uno los productos de la venta
CREATE OR REPLACE FUNCTION fn_ventas_09_devuelve_stock()
RETURNS TRIGGER AS $$
DECLARE v_detalle RECORD;
BEGIN
    IF NEW.estado_venta = 'Cancelada' AND OLD.estado_venta <> 'Cancelada' THEN
        FOR v_detalle IN SELECT id_producto, cantidad FROM DETALLESDEVENTAS WHERE id_venta = NEW.id_venta
        LOOP
            UPDATE PRODUCTOS
                SET stock = stock + v_detalle.cantidad
                WHERE id_producto = v_detalle.id_producto;
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_ventas_09_devuelve_stock
    BEFORE UPDATE ON VENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_ventas_09_devuelve_stock();


-- DETALLESDEVENTAS
-- Que un producto aparezca una sola vez en la venta, que la cantidad y el precio sean mayores que cero
-- y que el descuento no supere el valor de la línea ya lo cuidan las reglas de la tabla.

-- Modificar y eliminar
-- tg.restringe: los productos de una venta no se cambian ni se quitan; la venta se cancela
CREATE OR REPLACE FUNCTION fn_detallesdeventas_01_no_modificar()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION USING MESSAGE = 'De la venta solo se puede modificar el estado.',
    ERRCODE = 'A0015';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdeventas_01_no_modificar
    BEFORE UPDATE OR DELETE ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdeventas_01_no_modificar();


-- Adicionar
-- tg.restringe: el producto debe estar registrado como ropa, calzado o accesorio
-- (la función es la misma de los productos de una compra)
CREATE OR REPLACE TRIGGER tg_detallesdeventas_02_producto_con_tipo
    BEFORE INSERT ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detalles_producto_con_tipo();


-- tg.restringe: solo se pueden agregar productos mientras la venta esta 'Pendiente'
CREATE OR REPLACE FUNCTION fn_detallesdeventas_03_venta_pendiente()
RETURNS TRIGGER AS $$
DECLARE v_estado_venta VARCHAR(20);
BEGIN
    SELECT estado_venta INTO v_estado_venta FROM VENTAS WHERE id_venta = NEW.id_venta;
    IF v_estado_venta <> 'Pendiente' THEN
        RAISE EXCEPTION USING MESSAGE = 'Solo se pueden agregar productos a una venta Pendiente.',
        ERRCODE = 'A0018';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdeventas_03_venta_pendiente
    BEFORE INSERT ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdeventas_03_venta_pendiente();


-- tg.restringe: si la venta ya se facturó, no se le agregan más productos.
CREATE OR REPLACE FUNCTION fn_detallesdeventas_04_venta_sin_factura()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM FACTURASVENTA WHERE id_venta = NEW.id_venta) THEN
        RAISE EXCEPTION USING MESSAGE = 'No se pueden agregar productos a una venta que ya tiene factura.',
        ERRCODE = 'A0026';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdeventas_04_venta_sin_factura
    BEFORE INSERT ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdeventas_04_venta_sin_factura();


-- tg.restringe: no se pueden vender más unidades de las que hay en stock
CREATE OR REPLACE FUNCTION fn_detallesdeventas_05_stock_suficiente()
RETURNS TRIGGER AS $$
DECLARE v_stock INTEGER;
BEGIN
    SELECT stock INTO v_stock FROM PRODUCTOS WHERE id_producto = NEW.id_producto FOR UPDATE;
    IF v_stock < NEW.cantidad THEN
        RAISE EXCEPTION USING MESSAGE = 'No hay stock suficiente del producto para esta venta.',
        ERRCODE = 'A0019';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdeventas_05_stock_suficiente
    BEFORE INSERT ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdeventas_05_stock_suficiente();


-- tg.automatiza: el stock del producto se descuenta con lo vendido
CREATE OR REPLACE FUNCTION fn_detallesdeventas_06_descuenta_stock()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE PRODUCTOS
        SET stock = stock - NEW.cantidad
        WHERE id_producto = NEW.id_producto;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_detallesdeventas_06_descuenta_stock
    BEFORE INSERT ON DETALLESDEVENTAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_detallesdeventas_06_descuenta_stock();


-- Auxiliar de las reglas de facturas: es verdadero cuando lo unico que cambia es que se borran las
-- observaciones de una factura que pertenece a un cliente que ya pidio borrar su informacion
CREATE OR REPLACE FUNCTION fn_factura_borra_observaciones_de_retirado(o FACTURAS, n FACTURAS)
RETURNS BOOLEAN AS $$
    SELECT n.observaciones IS NULL
       AND (n.id_factura, n.fecha_emision, n.estado_factura, n.total)
           IS NOT DISTINCT FROM (o.id_factura, o.fecha_emision, o.estado_factura, o.total)
       AND EXISTS (SELECT 1 FROM FACTURASVENTA fv
                       JOIN VENTAS v ON v.id_venta = fv.id_venta
                       JOIN CLIENTES c ON c.id_cliente = v.id_cliente
                   WHERE fv.id_factura = o.id_factura AND c.fecha_retiro IS NOT NULL);
$$ LANGUAGE sql;



-- FACTURAS
-- Al adicionar, la fecha de emisión y el estado Emitida los pone la base sola. El total se calcula
-- cuando la factura se une a su venta o a su compra.

-- Eliminar
-- tg.restringe: no se puede eliminar una factura pagada
-- (si se elimina, su unión con la venta o la compra se borra con ella)
CREATE OR REPLACE FUNCTION fn_facturas_01_pagada_no_se_elimina()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estado_factura = 'Pagada' THEN
        RAISE EXCEPTION USING MESSAGE = 'Una factura pagada no se puede eliminar.',
        ERRCODE = 'A0022';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturas_01_pagada_no_se_elimina
    BEFORE DELETE ON FACTURAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturas_01_pagada_no_se_elimina();


-- Modificar
-- tg.restringe: una factura pagada no se puede modificar
CREATE OR REPLACE FUNCTION fn_facturas_02_pagada_no_se_modifica()
RETURNS TRIGGER AS $$
BEGIN
        IF OLD.estado_factura = 'Pagada' AND NOT fn_factura_borra_observaciones_de_retirado(OLD, NEW) THEN
        RAISE EXCEPTION USING MESSAGE = 'Una factura pagada no se puede modificar.',
        ERRCODE = 'A0020';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturas_02_pagada_no_se_modifica
    BEFORE UPDATE ON FACTURAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturas_02_pagada_no_se_modifica();


-- tg.restringe: una factura anulada tampoco vuelve a la vida.
-- camino valido es: 'Emitida' pasa a 'Pagada' o a 'Anulada', y ahí se queda.
CREATE OR REPLACE FUNCTION fn_facturas_03_anulada_no_se_modifica()
RETURNS TRIGGER AS $$
BEGIN
        IF OLD.estado_factura = 'Anulada' AND NOT fn_factura_borra_observaciones_de_retirado(OLD, NEW) THEN
        RAISE EXCEPTION USING MESSAGE = 'Una factura anulada no se puede modificar.',
        ERRCODE = 'A0030';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturas_03_anulada_no_se_modifica
    BEFORE UPDATE ON FACTURAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturas_03_anulada_no_se_modifica();


-- tg.restringe: solo se puede modificar el estado.
CREATE OR REPLACE FUNCTION fn_facturas_04_solo_estado()
RETURNS TRIGGER AS $$
BEGIN
    IF ((NEW.id_factura, NEW.fecha_emision, NEW.observaciones)
        IS DISTINCT FROM (OLD.id_factura, OLD.fecha_emision, OLD.observaciones)
        AND NOT fn_factura_borra_observaciones_de_retirado(OLD, NEW))
       OR (NEW.total <> OLD.total AND pg_trigger_depth() = 1) THEN
        RAISE EXCEPTION USING MESSAGE = 'De la factura solo se puede modificar el estado.',
        ERRCODE = 'A0021';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturas_04_solo_estado
    BEFORE UPDATE ON FACTURAS
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturas_04_solo_estado();


-- FACTURASVENTA
-- Que una venta tenga máximo una factura ya lo cuida la regla de venta única

-- Modificar y eliminar
-- tg.restringe: la factura no cambia de venta ni se separa de ella, solo cambia su estado.
-- Si se elimina la factura completa, esta parte se borra con ella, y eso sí se permite
CREATE OR REPLACE FUNCTION fn_facturasventa_01_no_separar()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' OR pg_trigger_depth() = 1 THEN
        RAISE EXCEPTION USING MESSAGE = 'De la factura solo se puede modificar el estado.',
        ERRCODE = 'A0021';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturasventa_01_no_separar
    BEFORE UPDATE OR DELETE ON FACTURASVENTA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturasventa_01_no_separar();


-- Adicionar
-- tg.restringe: una factura es de una venta o de una compra, nunca de las dos.
-- Con los productos ya pasaba igual (un producto es ropa, calzado o accesorio, uno solo), pero
-- con las facturas faltaba, y una misma factura podía quedar en una venta y en una compra a la vez.
CREATE OR REPLACE FUNCTION fn_facturasventa_02_no_es_de_compra()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM FACTURASCOMPRA WHERE id_factura = NEW.id_factura) THEN
        RAISE EXCEPTION USING MESSAGE = 'Esta factura ya es de una compra, no puede ser tambien de una venta.',
        ERRCODE = 'A0031';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturasventa_02_no_es_de_compra
    BEFORE INSERT ON FACTURASVENTA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturasventa_02_no_es_de_compra();


-- tg.restringe: solo se facturan ventas que no estén canceladas y que tengan productos
CREATE OR REPLACE FUNCTION fn_facturasventa_03_venta_facturable()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT estado_venta FROM VENTAS WHERE id_venta = NEW.id_venta) = 'Cancelada'
       OR NOT EXISTS (SELECT 1 FROM DETALLESDEVENTAS WHERE id_venta = NEW.id_venta) THEN
        RAISE EXCEPTION USING MESSAGE = 'Solo se pueden facturar ventas no canceladas y con productos.',
        ERRCODE = 'A0023';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturasventa_03_venta_facturable
    BEFORE INSERT ON FACTURASVENTA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturasventa_03_venta_facturable();


-- tg.automatiza: el total es la suma de cada producto de la venta: precio por cantidad, menos el descuento
CREATE OR REPLACE FUNCTION fn_facturasventa_04_calcula_total()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE FACTURAS
        SET total = (SELECT SUM(precio_venta * cantidad - COALESCE(descuento, 0))
                     FROM DETALLESDEVENTAS
                     WHERE id_venta = NEW.id_venta)
        WHERE id_factura = NEW.id_factura;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturasventa_04_calcula_total
    BEFORE INSERT ON FACTURASVENTA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturasventa_04_calcula_total();


-- FACTURASCOMPRA
-- Que una compra tenga máximo una factura ya lo cuida la regla de compra única

-- Modificar y eliminar
-- tg.restringe: la factura no cambia de compra ni se separa de ella, solo cambia su estado.
-- Si se elimina la factura completa, esta parte se borra con ella, y eso sí se permite
CREATE OR REPLACE FUNCTION fn_facturascompra_01_no_separar()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' OR pg_trigger_depth() = 1 THEN
        RAISE EXCEPTION USING MESSAGE = 'De la factura solo se puede modificar el estado.',
        ERRCODE = 'A0021';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturascompra_01_no_separar
    BEFORE UPDATE OR DELETE ON FACTURASCOMPRA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturascompra_01_no_separar();


-- Adicionar
-- tg.restringe: lo mismo pero al revés: si la factura ya es de una venta, no puede ser de una compra
CREATE OR REPLACE FUNCTION fn_facturascompra_02_no_es_de_venta()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM FACTURASVENTA WHERE id_factura = NEW.id_factura) THEN
        RAISE EXCEPTION USING MESSAGE = 'Esta factura ya es de una venta, no puede ser tambien de una compra.',
        ERRCODE = 'A0032';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturascompra_02_no_es_de_venta
    BEFORE INSERT ON FACTURASCOMPRA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturascompra_02_no_es_de_venta();


-- tg.restringe: solo se facturan compras que no estén canceladas y que tengan productos
CREATE OR REPLACE FUNCTION fn_facturascompra_03_compra_facturable()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT estado_compra FROM COMPRAS WHERE id_compra = NEW.id_compra) = 'Cancelada'
       OR NOT EXISTS (SELECT 1 FROM DETALLESDECOMPRAS WHERE id_compra = NEW.id_compra) THEN
        RAISE EXCEPTION USING MESSAGE = 'Solo se pueden facturar compras no canceladas y con productos.',
        ERRCODE = 'A0024';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturascompra_03_compra_facturable
    BEFORE INSERT ON FACTURASCOMPRA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturascompra_03_compra_facturable();


-- tg.automatiza: el total es la suma de (precio * cantidad) de los productos de la compra
CREATE OR REPLACE FUNCTION fn_facturascompra_04_calcula_total()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE FACTURAS
        SET total = (SELECT SUM(precio_compra * cantidad)
                     FROM DETALLESDECOMPRAS
                     WHERE id_compra = NEW.id_compra)
        WHERE id_factura = NEW.id_factura;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_facturascompra_04_calcula_total
    BEFORE INSERT ON FACTURASCOMPRA
    FOR EACH ROW
    EXECUTE FUNCTION fn_facturascompra_04_calcula_total();