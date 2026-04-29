-- ============================================================================
--  queries_referencia.sql
--
--  Coleccion de consultas que el backend (Node.js + pg) usara textualmente,
--  reemplazando los literales por parametros $1, $2, ...
--  Cada query esta documentada con su proposito, las tablas que toca y los
--  indices/vistas que la respaldan.
-- ============================================================================


-- ============================================================================
-- JOIN 1 -- Reporte de ventas detallado (multiples tablas)
-- Une cabecera de venta con cliente, empleado, lineas y producto.
-- Tambien existe la vista vista_ventas_detallada que contiene este mismo
-- resultado precalculado.
-- ============================================================================
SELECT
    v.id            AS venta_id,
    v.fecha_venta,
    v.total,
    c.nombre        AS cliente,
    e.nombre        AS empleado,
    p.nombre        AS producto,
    dv.cantidad,
    dv.precio_unitario,
    dv.subtotal
FROM ventas         v
JOIN clientes       c   ON c.id  = v.cliente_id
JOIN empleados      e   ON e.id  = v.empleado_id
JOIN detalle_venta  dv  ON dv.venta_id = v.id
JOIN productos      p   ON p.id  = dv.producto_id
ORDER BY v.fecha_venta DESC;


-- ============================================================================
-- JOIN 2 -- Productos con su categoria y proveedor
-- Soporta el modulo de inventario (lista principal con filtros).
-- En el backend, el filtro por categoria se aplica como WHERE c.id = $1.
-- ============================================================================
SELECT
    p.id,
    p.nombre        AS producto,
    p.descripcion,
    p.precio,
    p.stock,
    c.nombre        AS categoria,
    pr.nombre       AS proveedor,
    pr.telefono     AS proveedor_telefono
FROM productos      p
JOIN categorias     c   ON c.id  = p.categoria_id
JOIN proveedores    pr  ON pr.id = p.proveedor_id
ORDER BY p.nombre ASC;


-- ============================================================================
-- JOIN 3 -- Top empleados por ventas (ranking del mes / del periodo)
-- Junta ventas con empleados, agrupa y suma totales solo de ventas
-- completadas. El backend pasara el rango de fechas como $1 y $2.
-- ============================================================================
SELECT
    e.id            AS empleado_id,
    e.nombre        AS empleado,
    e.cargo,
    COUNT(v.id)     AS num_ventas,
    SUM(v.total)    AS total_vendido,
    AVG(v.total)    AS ticket_promedio
FROM empleados  e
JOIN ventas     v   ON v.empleado_id = e.id
WHERE v.estado = 'completada'
  -- AND v.fecha_venta BETWEEN $1 AND $2
GROUP BY e.id, e.nombre, e.cargo
ORDER BY total_vendido DESC
LIMIT 10;


-- ============================================================================
-- SUBQUERY 1 -- Productos con stock por debajo del promedio
-- Subquery escalar no correlacionado.
-- Util para alertas de reposicion en el dashboard.
-- ============================================================================
SELECT
    id,
    nombre,
    stock
FROM productos
WHERE stock < (SELECT AVG(stock) FROM productos)
ORDER BY stock ASC;


-- ============================================================================
-- SUBQUERY 2 -- Clientes activos (que han comprado al menos una vez)
-- Subquery correlacionado con EXISTS. Mas eficiente que IN cuando
-- detalle_venta crece, porque para detenerse en el primer match.
-- ============================================================================
SELECT
    c.id,
    c.nombre,
    c.email,
    c.telefono
FROM clientes c
WHERE EXISTS (
    SELECT 1
    FROM ventas v
    WHERE v.cliente_id = c.id
      AND v.estado = 'completada'
)
ORDER BY c.nombre ASC;

-- Variante equivalente con IN (la dejamos documentada como referencia):
-- SELECT id, nombre, email, telefono
-- FROM clientes
-- WHERE id IN (SELECT cliente_id FROM ventas WHERE estado = 'completada');


-- ============================================================================
-- GROUP BY + agregacion -- Ventas totales por mes
-- Soporta la grafica del dashboard. Usa DATE_TRUNC para agrupar por mes
-- calendario (compatible con el indice idx_ventas_fecha).
-- ============================================================================
SELECT
    DATE_TRUNC('month', fecha_venta) AS mes,
    COUNT(*)                          AS num_ventas,
    SUM(total)                        AS total_mes,
    AVG(total)                        AS ticket_promedio
FROM ventas
WHERE estado = 'completada'
GROUP BY DATE_TRUNC('month', fecha_venta)
ORDER BY mes DESC;


-- ============================================================================
-- GROUP BY + HAVING -- Categorias con mas de N productos
-- Filtra agrupaciones (no filas) usando HAVING. El umbral es parametro $1.
-- ============================================================================
SELECT
    c.id,
    c.nombre        AS categoria,
    COUNT(p.id)     AS total_productos
FROM categorias c
LEFT JOIN productos p ON p.categoria_id = c.id
GROUP BY c.id, c.nombre
HAVING COUNT(p.id) > 3   -- en backend: HAVING COUNT(p.id) > $1
ORDER BY total_productos DESC;


-- ============================================================================
-- CTE con WITH -- Top 10 clientes por gasto total
-- Primero una CTE agrega ventas por cliente y luego se hace el JOIN final.
-- ============================================================================
WITH ventas_por_cliente AS (
    SELECT
        cliente_id,
        COUNT(*)    AS num_ventas,
        SUM(total)  AS total_gastado
    FROM ventas
    WHERE estado = 'completada'
    GROUP BY cliente_id
)
SELECT
    c.id,
    c.nombre,
    c.email,
    vpc.num_ventas,
    vpc.total_gastado
FROM ventas_por_cliente vpc
JOIN clientes c ON c.id = vpc.cliente_id
ORDER BY vpc.total_gastado DESC
LIMIT 10;


-- ============================================================================
-- CTE adicional -- Productos mas vendidos por categoria (CTE + ranking)
-- Demuestra una CTE que calcula totales y otra que rankea por categoria.
-- ============================================================================
WITH ventas_producto AS (
    SELECT
        p.id            AS producto_id,
        p.nombre        AS producto,
        p.categoria_id,
        SUM(dv.cantidad) AS unidades_vendidas,
        SUM(dv.subtotal) AS ingresos
    FROM productos p
    JOIN detalle_venta dv ON dv.producto_id = p.id
    JOIN ventas        v  ON v.id = dv.venta_id AND v.estado = 'completada'
    GROUP BY p.id, p.nombre, p.categoria_id
)
SELECT
    c.nombre        AS categoria,
    vp.producto,
    vp.unidades_vendidas,
    vp.ingresos
FROM ventas_producto vp
JOIN categorias c ON c.id = vp.categoria_id
ORDER BY c.nombre, vp.unidades_vendidas DESC;


-- ============================================================================
-- TRANSACCION DE VENTA -- Flujo documentado (lo implementa el backend)
-- ============================================================================
-- El backend (con node-pg) ejecutara el siguiente flujo dentro de una unica
-- conexion en modo transaccion para garantizar atomicidad e integridad de
-- stock. Si CUALQUIER paso falla, se hace ROLLBACK completo.
--
-- BEGIN;
--   -- 1. Insertar la cabecera de la venta y obtener el id generado.
--   INSERT INTO ventas (cliente_id, empleado_id, total, estado)
--   VALUES ($1, $2, 0, 'pendiente')
--   RETURNING id;
--
--   -- 2. Para cada linea recibida desde el frontend (producto, cantidad):
--   --    a. Bloquear el renglon del producto para evitar carreras de stock.
--   SELECT stock, precio
--     FROM productos
--    WHERE id = $producto_id
--      FOR UPDATE;
--
--   --    b. Si stock < cantidad, abortar:
--   --       el backend hace `throw new Error('stock insuficiente')`,
--   --       lo que dispara el ROLLBACK del catch.
--
--   --    c. Insertar la linea correspondiente.
--   INSERT INTO detalle_venta
--       (venta_id, producto_id, cantidad, precio_unitario, subtotal)
--   VALUES ($venta_id, $producto_id, $cantidad, $precio, $cantidad * $precio);
--
--   --    d. Descontar inventario.
--   UPDATE productos
--      SET stock = stock - $cantidad
--    WHERE id = $producto_id;
--
--   -- 3. Recalcular el total de la venta (suma de subtotales) y marcarla
--   --    como completada.
--   UPDATE ventas v
--      SET total = (SELECT COALESCE(SUM(subtotal),0)
--                     FROM detalle_venta WHERE venta_id = v.id),
--          estado = 'completada'
--    WHERE v.id = $venta_id;
--
-- COMMIT;
--
-- En caso de excepcion (stock insuficiente, error de BD, etc.):
--   ROLLBACK;   -- Postgres deshace TODOS los cambios anteriores: la venta,
--               -- las lineas insertadas y el descuento de stock.
-- ============================================================================
