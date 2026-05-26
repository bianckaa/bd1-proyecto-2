const express = require('express');
const bcrypt  = require('bcrypt');
const { Usuario } = require('../models');
const router = express.Router();

// Esta ruta entera ya viene protegida con loginRequired(['rol_admin'])
// desde server.js, asi que aqui asumimos sesion + rol admin valido.

// GET /api/usuarios — lista todos los usuarios (sin password_hash)
router.get('/', async (_req, res) => {
  try {
    const usuarios = await Usuario.findAll({
      attributes: ['id', 'username', 'email', 'nombre_completo', 'rol', 'empleado_id'],
      order: [['username', 'ASC']],
    });
    res.json(usuarios);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET /api/usuarios/:id
router.get('/:id', async (req, res) => {
  try {
    const u = await Usuario.findByPk(req.params.id, {
      attributes: ['id', 'username', 'email', 'nombre_completo', 'rol', 'empleado_id'],
    });
    if (!u) return res.status(404).json({ error: 'Usuario no encontrado.' });
    res.json(u);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST /api/usuarios — crear nuevo usuario
router.post('/', async (req, res) => {
  const { username, email, password, nombre_completo, rol, empleado_id } = req.body;
  if (!username || !email || !password || !rol) {
    return res.status(400).json({ error: 'username, email, password y rol son requeridos.' });
  }
  try {
    const hash  = await bcrypt.hash(password, 10);
    const nuevo = await Usuario.create({
      username, email, password_hash: hash,
      nombre_completo: nombre_completo || null,
      empleado_id:     empleado_id     || null,
      rol,
    });
    res.status(201).json({ success: true, id: nuevo.id });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// PUT /api/usuarios/:id — actualizar usuario (cambio de rol, password, etc.)
router.put('/:id', async (req, res) => {
  const { email, password, nombre_completo, rol, empleado_id } = req.body;
  try {
    const u = await Usuario.findByPk(req.params.id);
    if (!u) return res.status(404).json({ error: 'Usuario no encontrado.' });

    const updates = {};
    if (email)           updates.email           = email;
    if (nombre_completo) updates.nombre_completo = nombre_completo;
    if (rol)             updates.rol             = rol;
    if (empleado_id !== undefined) updates.empleado_id = empleado_id;
    if (password)        updates.password_hash   = await bcrypt.hash(password, 10);

    await u.update(updates);
    res.json({ success: true });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// DELETE /api/usuarios/:id
router.delete('/:id', async (req, res) => {
  try {
    const eliminados = await Usuario.destroy({ where: { id: req.params.id } });
    if (eliminados === 0) return res.status(404).json({ error: 'Usuario no encontrado.' });
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
