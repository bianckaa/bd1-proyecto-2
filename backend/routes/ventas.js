const express         = require('express');
const pool            = require('../db');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

// GET /api/ventas — JOIN: lista de ventas con cliente y empleado
router.get('/', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        v.id          AS venta_id,
        v.fecha_venta,
        v.total,
        v.estado,
        c.id          AS cliente_id,
        c.nombre      AS cliente,
        e.id          AS empleado_id,
        e.nombre      AS empleado
      FROM ventas     v
      JOIN clientes   c ON c.id = v.cliente_id
      JOIN empleados  e ON e.id = v.empleado_id
      ORDER BY v.fecha_venta DESC
      LIMIT 100
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/ventas/:id — detalle completo de una venta
router.get('/:id', async (req, res) => {
  try {
    const cabecera = await pool.query(`
      SELECT v.*, c.nombre AS cliente, e.nombre AS empleado
      FROM ventas v
      JOIN clientes  c ON c.id = v.cliente_id
      JOIN empleados e ON e.id = v.empleado_id
      WHERE v.id = $1
    `, [req.params.id]);

    if (cabecera.rows.length === 0) return res.status(404).json({ error: 'Venta no encontrada.' });

    const detalle = await pool.query(`
      SELECT dv.*, p.nombre AS producto, p.precio AS precio_lista
      FROM detalle_venta dv
      JOIN productos p ON p.id = dv.producto_id
      WHERE dv.venta_id = $1
    `, [req.params.id]);

    res.json({ ...cabecera.rows[0], detalle: detalle.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/ventas — TRANSACCION EXPLICITA con BEGIN/COMMIT/ROLLBACK
router.post('/', requireAuth, async (req, res) => {
  const { cliente_id, empleado_id, productos } = req.body;

  if (!cliente_id || !empleado_id || !Array.isArray(productos) || productos.length === 0) {
    return res.status(400).json({ error: 'Datos incompletos: se requiere cliente, empleado y al menos un producto.' });
  }

  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // Calcular total preliminar
    let total = 0;
    for (const item of productos) {
      total += Number(item.cantidad) * Number(item.precio_unitario);
    }

    // Insertar cabecera de venta
    const ventaResult = await client.query(
      `INSERT INTO ventas (cliente_id, empleado_id, fecha_venta, total, estado)
       VALUES ($1, $2, NOW(), $3, 'completada') RETURNING id`,
      [cliente_id, empleado_id, total]
    );
    const venta_id = ventaResult.rows[0].id;

    // Procesar cada producto: verificar stock + insertar linea + descontar
    for (const item of productos) {
      // Bloquear la fila para evitar condicion de carrera
      const stockResult = await client.query(
        'SELECT stock, nombre FROM productos WHERE id = $1 FOR UPDATE',
        [item.producto_id]
      );

      if (stockResult.rows.length === 0) {
        throw new Error(`Producto con id ${item.producto_id} no existe.`);
      }

      const { stock, nombre } = stockResult.rows[0];
      if (stock < Number(item.cantidad)) {
        throw new Error(
          `Stock insuficiente para "${nombre}". Disponible: ${stock}, solicitado: ${item.cantidad}.`
        );
      }

      const subtotal = Number(item.cantidad) * Number(item.precio_unitario);

      await client.query(
        `INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario, subtotal)
         VALUES ($1, $2, $3, $4, $5)`,
        [venta_id, item.producto_id, item.cantidad, item.precio_unitario, subtotal]
      );

      await client.query(
        'UPDATE productos SET stock = stock - $1 WHERE id = $2',
        [item.cantidad, item.producto_id]
      );
    }

    await client.query('COMMIT');

    res.json({
      success:  true,
      venta_id,
      total,
      mensaje:  'Venta registrada correctamente.',
    });
  } catch (error) {
    await client.query('ROLLBACK');
    console.error('ROLLBACK en venta:', error.message);
    res.status(400).json({ error: error.message, rollback: true });
  } finally {
    client.release();
  }
});

module.exports = router;
