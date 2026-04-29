const express         = require('express');
const pool            = require('../db');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

router.get('/', async (_req, res) => {
  try {
    const r = await pool.query('SELECT * FROM proveedores ORDER BY nombre ASC');
    res.json(r.rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.get('/:id', async (req, res) => {
  try {
    const r = await pool.query('SELECT * FROM proveedores WHERE id=$1', [req.params.id]);
    if (!r.rows.length) return res.status(404).json({ error: 'Proveedor no encontrado.' });
    res.json(r.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.post('/', requireAuth, async (req, res) => {
  const { nombre, contacto, telefono, email, direccion } = req.body;
  if (!nombre) return res.status(400).json({ error: 'Nombre requerido.' });
  try {
    const r = await pool.query(
      `INSERT INTO proveedores (nombre, contacto, telefono, email, direccion)
       VALUES ($1,$2,$3,$4,$5) RETURNING id`,
      [nombre, contacto||null, telefono||null, email||null, direccion||null]
    );
    res.status(201).json({ success: true, id: r.rows[0].id });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, contacto, telefono, email, direccion } = req.body;
  try {
    const r = await pool.query(
      `UPDATE proveedores SET nombre=$1,contacto=$2,telefono=$3,email=$4,direccion=$5 WHERE id=$6`,
      [nombre, contacto||null, telefono||null, email||null, direccion||null, req.params.id]
    );
    if (!r.rowCount) return res.status(404).json({ error: 'Proveedor no encontrado.' });
    res.json({ success: true });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.delete('/:id', requireAuth, async (req, res) => {
  try {
    const r = await pool.query('DELETE FROM proveedores WHERE id=$1', [req.params.id]);
    if (!r.rowCount) return res.status(404).json({ error: 'Proveedor no encontrado.' });
    res.json({ success: true });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

module.exports = router;
