const express         = require('express');
const pool            = require('../db');
const { requireAuth } = require('../middleware/auth');
const router          = express.Router();

router.get('/', async (_req, res) => {
  try {
    const r = await pool.query('SELECT * FROM empleados ORDER BY nombre ASC');
    res.json(r.rows);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.get('/:id', async (req, res) => {
  try {
    const r = await pool.query('SELECT * FROM empleados WHERE id=$1', [req.params.id]);
    if (!r.rows.length) return res.status(404).json({ error: 'Empleado no encontrado.' });
    res.json(r.rows[0]);
  } catch (err) { res.status(500).json({ error: err.message }); }
});

router.post('/', requireAuth, async (req, res) => {
  const { nombre, cargo, email, telefono, fecha_contratacion } = req.body;
  if (!nombre || !cargo || !email) return res.status(400).json({ error: 'Nombre, cargo y email son requeridos.' });
  try {
    const r = await pool.query(
      `INSERT INTO empleados (nombre, cargo, email, telefono, fecha_contratacion)
       VALUES ($1,$2,$3,$4,$5) RETURNING id`,
      [nombre, cargo, email, telefono||null, fecha_contratacion||new Date().toISOString().slice(0,10)]
    );
    res.status(201).json({ success: true, id: r.rows[0].id });
  } catch (err) {
    if (err.code === '23505') return res.status(409).json({ error: 'Email ya registrado.' });
    res.status(500).json({ error: err.message });
  }
});

router.put('/:id', requireAuth, async (req, res) => {
  const { nombre, cargo, email, telefono, fecha_contratacion } = req.body;
  try {
    const r = await pool.query(
      `UPDATE empleados SET nombre=$1,cargo=$2,email=$3,telefono=$4,fecha_contratacion=$5 WHERE id=$6`,
      [nombre, cargo, email, telefono||null, fecha_contratacion, req.params.id]
    );
    if (!r.rowCount) return res.status(404).json({ error: 'Empleado no encontrado.' });
    res.json({ success: true });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

module.exports = router;
