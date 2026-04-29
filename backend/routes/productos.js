const express      = require('express');
const pool         = require('../db');
const { requireAuth } = require('../middleware/auth');
const router       = express.Router();

// GET /api/productos  — usa la vista vista_inventario (cumple req. VIEW)
router.get('/', async (_req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM vista_inventario ORDER BY producto ASC'
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/productos/stock-bajo  — subquery: stock < promedio
// IMPORTANTE: esta ruta debe ir ANTES de /:id para no ser capturada por el param
router.get('/stock-bajo', async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT
        p.id,
        p.nombre,
        p.stock,
        ROUND((SELECT AVG(stock) FROM productos), 2) AS stock_promedio,
        c.nombre AS categoria
      FROM productos p
      JOIN categorias c ON c.id = p.categoria_id
      WHERE p.stock < (SELECT AVG(stock) FROM productos)
      ORDER BY p.stock ASC
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/productos/:id
router.get('/:id', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM vista_inventario WHERE id = $1',
      [req.params.id]
    );
    if (result.rows.length === 0) return res.status(404).json({ error: 'Producto no encontrado.' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/productos
router.post('/', requireAuth, async (req, res) => {
  const { nombre, descripcion, precio, stock, categoria_id, proveedor_id } = req.body;
  if (!nombre || !precio || stock === undefined || !categoria_id || !proveedor_id) {
    return res.status(400).json({ error: 'Faltan campos requeridos.' });
  }
  try {
    const result = await pool.query(
      `INSERT INTO productos (nombre, descripcion, precio, stock, categoria_id, proveedor_id)
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING id`,
      [nombre, descripcion || null, precio, stock, categoria_id, proveedor_id]
    );
    res.status(201).json({ success: true, id: result.rows[0].id });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// PUT /api/productos/:id
router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, descripcion, precio, stock, categoria_id, proveedor_id } = req.body;
  try {
    const result = await pool.query(
      `UPDATE productos
       SET nombre = $1, descripcion = $2, precio = $3, stock = $4,
           categoria_id = $5, proveedor_id = $6
       WHERE id = $7`,
      [nombre, descripcion || null, precio, stock, categoria_id, proveedor_id, req.params.id]
    );
    if (result.rowCount === 0) return res.status(404).json({ error: 'Producto no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE /api/productos/:id
router.delete('/:id', requireAuth, async (req, res) => {
  try {
    const result = await pool.query('DELETE FROM productos WHERE id = $1', [req.params.id]);
    if (result.rowCount === 0) return res.status(404).json({ error: 'Producto no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
