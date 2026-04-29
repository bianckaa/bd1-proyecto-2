const express         = require('express');
const pool            = require('../db');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

router.get('/', async (_req, res) => {
  try {
    const r = await pool.query('SELECT * FROM categorias ORDER BY nombre ASC');
    res.json(r.rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.get('/:id', async (req, res) => {
  try {
    const r = await pool.query('SELECT * FROM categorias WHERE id = $1', [req.params.id]);
    if (!r.rows.length) return res.status(404).json({ error: 'Categoria no encontrada.' });
    res.json(r.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.post('/', requireAuth, async (req, res) => {
  const { nombre, descripcion } = req.body;
  if (!nombre) return res.status(400).json({ error: 'Nombre requerido.' });
  try {
    const r = await pool.query(
      'INSERT INTO categorias (nombre, descripcion) VALUES ($1, $2) RETURNING id',
      [nombre, descripcion || null]
    );
    res.status(201).json({ success: true, id: r.rows[0].id });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, descripcion } = req.body;
  try {
    const r = await pool.query(
      'UPDATE categorias SET nombre=$1, descripcion=$2 WHERE id=$3',
      [nombre, descripcion || null, req.params.id]
    );
    if (!r.rowCount) return res.status(404).json({ error: 'Categoria no encontrada.' });
    res.json({ success: true });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.delete('/:id', requireAuth, async (req, res) => {
  try {
    const r = await pool.query('DELETE FROM categorias WHERE id=$1', [req.params.id]);
    if (!r.rowCount) return res.status(404).json({ error: 'Categoria no encontrada.' });
    res.json({ success: true });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

module.exports = router;
