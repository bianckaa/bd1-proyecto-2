const express = require('express');
const bcrypt  = require('bcrypt');
const pool    = require('../db');
const router  = express.Router();

// POST /api/auth/login
router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email y contrasena son requeridos.' });
  }

  try {
    const result = await pool.query(
      `SELECT u.id, u.email, u.password_hash, u.rol,
              e.nombre AS nombre_empleado
       FROM usuarios u
       LEFT JOIN empleados e ON e.id = u.empleado_id
       WHERE u.email = $1`,
      [email.trim().toLowerCase()]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Credenciales incorrectas.' });
    }

    const user = result.rows[0];
    const match = await bcrypt.compare(password, user.password_hash);
    if (!match) {
      return res.status(401).json({ error: 'Credenciales incorrectas.' });
    }

    // Guardar sesion
    req.session.userId    = user.id;
    req.session.userEmail = user.email;
    req.session.userRol   = user.rol;
    req.session.userName  = user.nombre_empleado || user.email;

    return res.json({
      success: true,
      user: {
        id:     user.id,
        email:  user.email,
        rol:    user.rol,
        nombre: user.nombre_empleado || user.email,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error interno al iniciar sesion.' });
  }
});

// POST /api/auth/logout
router.post('/logout', (req, res) => {
  req.session.destroy((err) => {
    if (err) return res.status(500).json({ error: 'No se pudo cerrar la sesion.' });
    res.clearCookie('connect.sid');
    return res.json({ success: true });
  });
});

// GET /api/auth/me — verifica si hay sesion activa
router.get('/me', (req, res) => {
  if (!req.session || !req.session.userId) {
    return res.status(401).json({ error: 'Sin sesion activa.' });
  }
  return res.json({
    id:     req.session.userId,
    email:  req.session.userEmail,
    rol:    req.session.userRol,
    nombre: req.session.userName,
  });
});

module.exports = router;
