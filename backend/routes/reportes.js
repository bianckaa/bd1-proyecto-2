const express         = require('express');
const pool            = require('../db');
const { sequelize }   = require('../models');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

// -----------------------------------------------------------------------------
// GET /api/reportes/ventas?desde=YYYY-MM-DD&hasta=YYYY-MM-DD
//   Invoca sp_reporte_ventas_periodo() — FUNCTION RETURNS TABLE.
// -----------------------------------------------------------------------------
router.get('/ventas', async (req, res) => {
  const desde = req.query.desde;
  const hasta = req.query.hasta;
  if (!desde || !hasta) {
    return res.status(400).json({ error: 'Parametros "desde" y "hasta" son requeridos (YYYY-MM-DD).' });
  }
  try {
    const rows = await sequelize.query(
      `SELECT * FROM sp_reporte_ventas_periodo(:desde, :hasta)`,
      {
        replacements: { desde, hasta },
        type: sequelize.QueryTypes.SELECT,
      }
    );
    res.json(rows);
  } catch (err) {
    const msg = err.original ? err.original.message : err.message;
    res.status(400).json({ error: msg });
  }
});

// GET /api/reportes/ventas-por-mes — GROUP BY + SUM
router.get('/ventas-por-mes', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        TO_CHAR(DATE_TRUNC('month', fecha_venta), 'YYYY-MM') AS mes,
        TO_CHAR(DATE_TRUNC('month', fecha_venta), 'Mon YYYY') AS mes_label,
        COUNT(*)::int                                          AS num_ventas,
        ROUND(SUM(total)::numeric, 2)                          AS total_mes,
        ROUND(AVG(total)::numeric, 2)                          AS ticket_promedio
      FROM ventas
      WHERE estado = 'completada'
      GROUP BY DATE_TRUNC('month', fecha_venta)
      ORDER BY DATE_TRUNC('month', fecha_venta) DESC
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/reportes/top-clientes — CTE WITH
router.get('/top-clientes', async (_req, res) => {
  try {
    const result = await pool.query(`
      WITH ventas_por_cliente AS (
        SELECT
          cliente_id,
          COUNT(*)::int      AS num_compras,
          SUM(total)         AS total_gastado
        FROM ventas
        WHERE estado = 'completada'
        GROUP BY cliente_id
      )
      SELECT
        c.id,
        c.nombre,
        c.email,
        vpc.num_compras,
        ROUND(vpc.total_gastado::numeric, 2) AS total_gastado
      FROM ventas_por_cliente vpc
      JOIN clientes c ON c.id = vpc.cliente_id
      ORDER BY vpc.total_gastado DESC
      LIMIT 10
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/reportes/ventas-detalladas — JOIN multiple (usa la vista)
router.get('/ventas-detalladas', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        v.id            AS venta_id,
        TO_CHAR(v.fecha_venta, 'YYYY-MM-DD') AS fecha,
        c.nombre        AS cliente,
        e.nombre        AS empleado,
        p.nombre        AS producto,
        cat.nombre      AS categoria,
        dv.cantidad,
        dv.precio_unitario,
        dv.subtotal,
        v.estado
      FROM ventas         v
      JOIN clientes       c   ON c.id   = v.cliente_id
      JOIN empleados      e   ON e.id   = v.empleado_id
      JOIN detalle_venta  dv  ON dv.venta_id = v.id
      JOIN productos      p   ON p.id   = dv.producto_id
      JOIN categorias     cat ON cat.id = p.categoria_id
      ORDER BY v.fecha_venta DESC
      LIMIT 200
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/reportes/productos-por-categoria — GROUP BY + HAVING
router.get('/productos-por-categoria', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        c.id,
        c.nombre   AS categoria,
        COUNT(p.id)::int AS total_productos
      FROM categorias c
      LEFT JOIN productos p ON p.categoria_id = c.id
      GROUP BY c.id, c.nombre
      HAVING COUNT(p.id) > 2
      ORDER BY total_productos DESC
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/reportes/top-empleados — JOIN + GROUP BY
router.get('/top-empleados', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        e.id,
        e.nombre        AS empleado,
        e.cargo,
        COUNT(v.id)::int       AS num_ventas,
        ROUND(SUM(v.total)::numeric, 2) AS total_vendido
      FROM empleados e
      JOIN ventas    v ON v.empleado_id = e.id
      WHERE v.estado = 'completada'
      GROUP BY e.id, e.nombre, e.cargo
      ORDER BY total_vendido DESC
      LIMIT 10
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/reportes/ventas-detalladas/csv — exportar a CSV
router.get('/ventas-detalladas/csv', requireAuth, async (_req, res) => {
  try {
    const { Parser } = require('json2csv');
    const result = await pool.query(`
      SELECT
        v.id                                    AS venta_id,
        TO_CHAR(v.fecha_venta, 'YYYY-MM-DD')   AS fecha,
        v.total,
        v.estado,
        c.nombre                                AS cliente,
        c.email                                 AS email_cliente,
        e.nombre                                AS empleado,
        p.nombre                                AS producto,
        dv.cantidad,
        dv.precio_unitario,
        dv.subtotal
      FROM ventas         v
      JOIN clientes       c   ON c.id   = v.cliente_id
      JOIN empleados      e   ON e.id   = v.empleado_id
      JOIN detalle_venta  dv  ON dv.venta_id = v.id
      JOIN productos      p   ON p.id   = dv.producto_id
      ORDER BY v.fecha_venta DESC
    `);

    const fields = [
      { label: 'ID Venta',         value: 'venta_id' },
      { label: 'Fecha',            value: 'fecha' },
      { label: 'Total',            value: 'total' },
      { label: 'Estado',           value: 'estado' },
      { label: 'Cliente',          value: 'cliente' },
      { label: 'Email Cliente',    value: 'email_cliente' },
      { label: 'Empleado',         value: 'empleado' },
      { label: 'Producto',         value: 'producto' },
      { label: 'Cantidad',         value: 'cantidad' },
      { label: 'Precio Unitario',  value: 'precio_unitario' },
      { label: 'Subtotal',         value: 'subtotal' },
    ];

    const parser = new Parser({ fields });
    const csv    = parser.parse(result.rows);

    res.header('Content-Type', 'text/csv; charset=utf-8');
    res.header('Content-Disposition', 'attachment; filename="reporte_ventas.csv"');
    res.send('﻿' + csv);   // BOM para compatibilidad con Excel
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
