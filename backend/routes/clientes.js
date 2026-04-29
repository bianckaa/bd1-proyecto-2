const express         = require('express');
const pool            = require('../db');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

// GET /api/clientes
router.get('/', async (_req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM clientes ORDER BY nombre ASC'
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/clientes/activos — subquery EXISTS (clientes con al menos 1 compra)
router.get('/activos', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT c.id, c.nombre, c.email, c.telefono, c.direccion, c.fecha_registro,
             (SELECT COUNT(*) FROM ventas v
              WHERE v.cliente_id = c.id AND v.estado = 'completada') AS total_compras
      FROM clientes c
      WHERE EXISTS (
        SELECT 1 FROM ventas v
        WHERE v.cliente_id = c.id AND v.estado = 'completada'
      )
      ORDER BY total_compras DESC
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/clientes/:id
router.get('/:id', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM clientes WHERE id = $1', [req.params.id]);
    if (result.rows.length === 0) return res.status(404).json({ error: 'Cliente no encontrado.' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/clientes
router.post('/', requireAuth, async (req, res) => {
  const { nombre, email, telefono, direccion } = req.body;
  if (!nombre) return res.status(400).json({ error: 'El nombre es requerido.' });
  try {
    const result = await pool.query(
      `INSERT INTO clientes (nombre, email, telefono, direccion)
       VALUES ($1, $2, $3, $4) RETURNING id`,
      [nombre, email || null, telefono || null, direccion || null]
    );
    res.status(201).json({ success: true, id: result.rows[0].id });
  } catch (err) {
    if (err.code === '23505') return res.status(409).json({ error: 'El email ya esta registrado.' });
    res.status(500).json({ error: err.message });
  }
});

// PUT /api/clientes/:id
router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, email, telefono, direccion } = req.body;
  try {
    const result = await pool.query(
      `UPDATE clientes SET nombre = $1, email = $2, telefono = $3, direccion = $4 WHERE id = $5`,
      [nombre, email || null, telefono || null, direccion || null, req.params.id]
    );
    if (result.rowCount === 0) return res.status(404).json({ error: 'Cliente no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    if (err.code === '23505') return res.status(409).json({ error: 'El email ya esta registrado.' });
    res.status(500).json({ error: err.message });
  }
});

// DELETE /api/clientes/:id
router.delete('/:id', requireAuth, async (req, res) => {
  try {
    const result = await pool.query('DELETE FROM clientes WHERE id = $1', [req.params.id]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Cliente no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    if (err.code === '23503') return res.status(409).json({ error: 'No se puede eliminar: el cliente tiene ventas registradas.' });
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
