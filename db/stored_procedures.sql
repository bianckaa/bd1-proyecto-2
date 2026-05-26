-- ============================================================================
--  stored_procedures.sql
--  Proyecto 3 - Bases de Datos 1 (cc3088) - UVG
--
--  Define la tabla log_stock + 5 stored procedures/functions:
--    SP 1: sp_registrar_venta       (PROCEDURE, OUT p_venta_id, EXCEPTION)
--    SP 2: sp_actualizar_stock      (PROCEDURE, OUT p_stock_nuevo, EXCEPTION)
--    SP 3: sp_reporte_ventas_periodo (FUNCTION, RETURNS TABLE)
--    SP 4: sp_crear_producto        (PROCEDURE, OUT p_producto_id, EXCEPTION)
--    SP 5: sp_dashboard_resumen     (FUNCTION, RETURNS TABLE)
--
--  Nota de implementacion: en PostgreSQL los PROCEDURES pueden tener parametros
--  INOUT (equivalente a OUT) y control de transacciones (COMMIT/ROLLBACK).
--    - sp_registrar_venta gestiona su PROPIA transaccion: hace COMMIT al exito
--      y ROLLBACK ante error (ver patron de bloque anidado mas abajo). El
--      backend lo invoca SIN envolverlo en una transaccion de Sequelize.
--    - sp_actualizar_stock y sp_crear_producto usan bloque EXCEPTION + RAISE;
--      el backend los envuelve en sequelize.transaction() y hace el ROLLBACK.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Tabla log_stock (Paso 3 del prompt)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS log_stock CASCADE;

CREATE TABLE log_stock (
    id                SERIAL PRIMARY KEY,
    producto_id       INTEGER       NOT NULL,
    operacion         VARCHAR(10)   NOT NULL,
    cantidad          INTEGER       NOT NULL,
    fecha             TIMESTAMP     NOT NULL DEFAULT NOW(),
    stock_resultante  INTEGER       NOT NULL,
    CONSTRAINT fk_log_stock_producto
        FOREIGN KEY (producto_id) REFERENCES productos(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_log_stock_operacion
        CHECK (operacion IN ('ENTRADA', 'SALIDA')),
    CONSTRAINT chk_log_stock_cantidad
        CHECK (cantidad > 0)
);

CREATE INDEX idx_log_stock_producto ON log_stock(producto_id);
CREATE INDEX idx_log_stock_fecha    ON log_stock(fecha);


-- ============================================================================
-- SP 1: sp_registrar_venta
--   Recibe cliente, empleado y un JSON [{producto_id, cantidad}, ...].
--   Inserta cabecera + detalle, valida stock, descuenta inventario, calcula
--   total. Devuelve el ID de la venta creada en el parametro OUT.
--   En caso de cualquier error (stock insuficiente, producto inexistente,
--   etc.) hace RAISE EXCEPTION y el bloque PL/pgSQL aborta atomicamente.
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_registrar_venta(INTEGER, INTEGER, JSONB, INTEGER);

CREATE PROCEDURE sp_registrar_venta(
    IN  p_cliente_id    INTEGER,
    IN  p_empleado_id   INTEGER,
    IN  p_items         JSONB,
    INOUT p_venta_id    INTEGER DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_item        JSONB;
    v_producto_id INTEGER;
    v_cantidad    INTEGER;
    v_stock       INTEGER;
    v_precio      NUMERIC(10,2);
    v_nombre      VARCHAR(150);
    v_subtotal    NUMERIC(12,2);
    v_total       NUMERIC(12,2) := 0;
    v_error       TEXT          := NULL;
BEGIN
    -- ========================================================================
    -- TRANSACCION EXPLICITA con COMMIT / ROLLBACK gestionados por el propio SP.
    --
    --   El bloque interno (que SI tiene EXCEPTION) ejecuta toda la operacion y
    --   captura cualquier error en v_error. El bloque externo decide:
    --       - si hubo error  -> ROLLBACK  (deshace cabecera + detalles + stock)
    --       - si todo bien    -> COMMIT
    --
    --   Nota PostgreSQL: COMMIT/ROLLBACK no pueden ejecutarse dentro de un
    --   bloque que tenga clausula EXCEPTION (eso abre una subtransaccion). Por
    --   eso el control transaccional vive en el bloque externo, sin EXCEPTION.
    --   Para que el SP controle la transaccion, el backend invoca el CALL SIN
    --   envolverlo en una transaccion de Sequelize.
    -- ========================================================================
    BEGIN
        -- Validacion de parametros
        IF p_cliente_id IS NULL OR p_empleado_id IS NULL THEN
            RAISE EXCEPTION 'cliente y empleado son obligatorios.';
        END IF;
        IF p_items IS NULL OR jsonb_array_length(p_items) = 0 THEN
            RAISE EXCEPTION 'la lista de productos esta vacia.';
        END IF;

        -- Inserta cabecera con total preliminar = 0
        INSERT INTO ventas (cliente_id, empleado_id, total, estado)
        VALUES (p_cliente_id, p_empleado_id, 0, 'completada')
        RETURNING id INTO p_venta_id;

        -- Procesa cada item
        FOR v_item IN SELECT * FROM jsonb_array_elements(p_items) LOOP
            v_producto_id := (v_item->>'producto_id')::INTEGER;
            v_cantidad    := (v_item->>'cantidad')::INTEGER;

            IF v_cantidad IS NULL OR v_cantidad <= 0 THEN
                RAISE EXCEPTION 'cantidad invalida para producto %.', v_producto_id;
            END IF;

            -- Lock pesimista sobre la fila del producto
            SELECT stock, precio, nombre
              INTO v_stock, v_precio, v_nombre
              FROM productos
             WHERE id = v_producto_id
               FOR UPDATE;

            IF NOT FOUND THEN
                RAISE EXCEPTION 'Producto con id % no existe.', v_producto_id;
            END IF;

            IF v_stock < v_cantidad THEN
                RAISE EXCEPTION 'Stock insuficiente para "%": disponible %, solicitado %.',
                                v_nombre, v_stock, v_cantidad;
            END IF;

            v_subtotal := v_cantidad * v_precio;
            v_total    := v_total + v_subtotal;

            INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal)
            VALUES (p_venta_id, v_producto_id, v_cantidad, v_precio, v_subtotal);

            UPDATE productos
               SET stock = stock - v_cantidad
             WHERE id = v_producto_id;
        END LOOP;

        -- Actualiza el total final calculado desde detalle_venta
        UPDATE ventas SET total = v_total WHERE id = p_venta_id;

    EXCEPTION
        WHEN OTHERS THEN
            -- Captura el mensaje del error para manejarlo en el bloque externo
            v_error := SQLERRM;
    END;

    -- Control transaccional explicito
    IF v_error IS NOT NULL THEN
        ROLLBACK;                       -- transaccion revertida ante el error
        RAISE EXCEPTION 'sp_registrar_venta (ROLLBACK): %', v_error;
    ELSE
        COMMIT;                         -- transaccion confirmada
    END IF;
END;
$$;


-- ============================================================================
-- SP 2: sp_actualizar_stock
--   Operaciones 'ENTRADA' y 'SALIDA'. Valida stock para SALIDA.
--   Registra cada movimiento en log_stock.
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_actualizar_stock(INTEGER, INTEGER, VARCHAR, INTEGER);

CREATE PROCEDURE sp_actualizar_stock(
    IN    p_producto_id  INTEGER,
    IN    p_cantidad     INTEGER,
    IN    p_operacion    VARCHAR(10),
    INOUT p_stock_nuevo  INTEGER DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_stock_actual INTEGER;
    v_nombre       VARCHAR(150);
BEGIN
    -- Validaciones
    IF p_operacion NOT IN ('ENTRADA', 'SALIDA') THEN
        RAISE EXCEPTION 'sp_actualizar_stock: operacion debe ser ENTRADA o SALIDA (recibio %).', p_operacion;
    END IF;

    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'sp_actualizar_stock: cantidad debe ser un entero positivo.';
    END IF;

    -- Lock sobre la fila del producto
    SELECT stock, nombre
      INTO v_stock_actual, v_nombre
      FROM productos
     WHERE id = p_producto_id
       FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'sp_actualizar_stock: producto % no existe.', p_producto_id;
    END IF;

    IF p_operacion = 'SALIDA' AND v_stock_actual < p_cantidad THEN
        RAISE EXCEPTION 'Stock insuficiente para SALIDA de "%": disponible %, solicitado %.',
                        v_nombre, v_stock_actual, p_cantidad;
    END IF;

    -- Actualiza stock segun la operacion
    IF p_operacion = 'ENTRADA' THEN
        p_stock_nuevo := v_stock_actual + p_cantidad;
    ELSE
        p_stock_nuevo := v_stock_actual - p_cantidad;
    END IF;

    UPDATE productos SET stock = p_stock_nuevo WHERE id = p_producto_id;

    -- Registra el movimiento
    INSERT INTO log_stock (producto_id, operacion, cantidad, stock_resultante)
    VALUES (p_producto_id, p_operacion, p_cantidad, p_stock_nuevo);

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
$$;


-- ============================================================================
-- SP 3: sp_reporte_ventas_periodo
--   Retorna por cada empleado: nro de ventas, monto total y producto mas
--   vendido (por cantidad de unidades) en el rango [p_fecha_inicio, p_fecha_fin].
--   Solo lectura: implementado como FUNCTION RETURNS TABLE.
-- ============================================================================
DROP FUNCTION IF EXISTS sp_reporte_ventas_periodo(DATE, DATE);

CREATE FUNCTION sp_reporte_ventas_periodo(
    p_fecha_inicio DATE,
    p_fecha_fin    DATE
)
RETURNS TABLE (
    empleado              VARCHAR,
    total_ventas          BIGINT,
    monto_total           NUMERIC,
    producto_mas_vendido  VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        e.nombre::VARCHAR                              AS empleado,
        COUNT(DISTINCT v.id)::BIGINT                   AS total_ventas,
        COALESCE(SUM(v.total), 0)::NUMERIC             AS monto_total,
        (
            SELECT p.nombre::VARCHAR
              FROM detalle_venta dv2
              JOIN productos     p  ON p.id  = dv2.producto_id
              JOIN ventas        v2 ON v2.id = dv2.venta_id
             WHERE v2.empleado_id = e.id
               AND v2.fecha_venta::DATE BETWEEN p_fecha_inicio AND p_fecha_fin
             GROUP BY p.nombre
             ORDER BY SUM(dv2.cantidad) DESC
             LIMIT 1
        ) AS producto_mas_vendido
    FROM empleados e
    LEFT JOIN ventas v
           ON v.empleado_id = e.id
          AND v.fecha_venta::DATE BETWEEN p_fecha_inicio AND p_fecha_fin
    GROUP BY e.id, e.nombre
    HAVING COUNT(v.id) > 0
    ORDER BY monto_total DESC;
END;
$$;


-- ============================================================================
-- SP 4: sp_crear_producto
--   Valida precio > 0 y stock >= 0; inserta y devuelve ID en OUT.
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_crear_producto(VARCHAR, VARCHAR, NUMERIC, INTEGER, INTEGER, INTEGER, INTEGER);

CREATE PROCEDURE sp_crear_producto(
    IN    p_nombre       VARCHAR(150),
    IN    p_descripcion  VARCHAR(500),
    IN    p_precio       NUMERIC(10,2),
    IN    p_stock        INTEGER,
    IN    p_categoria_id INTEGER,
    IN    p_proveedor_id INTEGER,
    INOUT p_producto_id  INTEGER DEFAULT NULL
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Validaciones
    IF p_nombre IS NULL OR length(trim(p_nombre)) = 0 THEN
        RAISE EXCEPTION 'sp_crear_producto: nombre es obligatorio.';
    END IF;
    IF p_precio IS NULL OR p_precio <= 0 THEN
        RAISE EXCEPTION 'sp_crear_producto: precio debe ser mayor que 0 (recibio %).', p_precio;
    END IF;
    IF p_stock IS NULL OR p_stock < 0 THEN
        RAISE EXCEPTION 'sp_crear_producto: stock debe ser >= 0 (recibio %).', p_stock;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM categorias  WHERE id = p_categoria_id) THEN
        RAISE EXCEPTION 'sp_crear_producto: categoria % no existe.', p_categoria_id;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM proveedores WHERE id = p_proveedor_id) THEN
        RAISE EXCEPTION 'sp_crear_producto: proveedor % no existe.', p_proveedor_id;
    END IF;

    INSERT INTO productos (nombre, descripcion, precio, stock, categoria_id, proveedor_id)
    VALUES (p_nombre, p_descripcion, p_precio, p_stock, p_categoria_id, p_proveedor_id)
    RETURNING id INTO p_producto_id;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
$$;


-- ============================================================================
-- SP 5: sp_dashboard_resumen
--   Devuelve una sola fila con metricas globales para el dashboard.
-- ============================================================================
DROP FUNCTION IF EXISTS sp_dashboard_resumen();

CREATE FUNCTION sp_dashboard_resumen()
RETURNS TABLE (
    total_productos       BIGINT,
    productos_bajo_stock  BIGINT,
    ventas_hoy            BIGINT,
    ingresos_hoy          NUMERIC,
    clientes_activos      BIGINT
)
LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        (SELECT COUNT(*)::BIGINT FROM productos),
        (SELECT COUNT(*)::BIGINT FROM productos WHERE stock < 10),
        (SELECT COUNT(*)::BIGINT FROM ventas WHERE fecha_venta::DATE = CURRENT_DATE),
        (SELECT COALESCE(SUM(total), 0)::NUMERIC FROM ventas WHERE fecha_venta::DATE = CURRENT_DATE),
        (SELECT COUNT(DISTINCT cliente_id)::BIGINT FROM ventas);
END;
$$;


-- ============================================================================
-- GRANT EXECUTE: los roles necesitan permiso para invocar los procedures.
-- ============================================================================
GRANT EXECUTE ON PROCEDURE sp_registrar_venta(INTEGER, INTEGER, JSONB, INTEGER)
    TO rol_admin, rol_gerente, rol_vendedor;

GRANT EXECUTE ON PROCEDURE sp_actualizar_stock(INTEGER, INTEGER, VARCHAR, INTEGER)
    TO rol_admin, rol_gerente, rol_bodeguero, rol_vendedor;

GRANT EXECUTE ON FUNCTION  sp_reporte_ventas_periodo(DATE, DATE)
    TO rol_admin, rol_gerente, rol_auditor;

GRANT EXECUTE ON PROCEDURE sp_crear_producto(VARCHAR, VARCHAR, NUMERIC, INTEGER, INTEGER, INTEGER, INTEGER)
    TO rol_admin, rol_gerente;

GRANT EXECUTE ON FUNCTION  sp_dashboard_resumen()
    TO rol_admin, rol_gerente, rol_vendedor, rol_bodeguero, rol_auditor;

-- log_stock: lectura para auditor/admin/gerente/bodeguero, escritura solo via SP
GRANT SELECT ON log_stock TO rol_admin, rol_gerente, rol_bodeguero, rol_auditor;
GRANT INSERT ON log_stock TO rol_admin, rol_gerente, rol_bodeguero;
GRANT USAGE, SELECT ON SEQUENCE log_stock_id_seq TO rol_admin, rol_gerente, rol_bodeguero;


DO $$
BEGIN
    RAISE NOTICE 'Stored procedures creados: sp_registrar_venta, sp_actualizar_stock, sp_reporte_ventas_periodo, sp_crear_producto, sp_dashboard_resumen';
    RAISE NOTICE 'Tabla log_stock creada con FK a productos.';
END $$;
