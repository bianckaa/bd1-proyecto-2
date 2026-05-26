const express = require('express');
const bcrypt  = require('bcrypt');
const pool    = require('../db');
const router  = express.Router();

// -----------------------------------------------------------------------------
// HANDLERS — exportados para poder reusarse en aliases (POST /login)
// -----------------------------------------------------------------------------

async function loginHandler(req, res) {
  const { username, email, password } = req.body;
  const identificador = (username || email || '').trim().toLowerCase();

  if (!identificador || !password) {
    return res.status(400).json({ error: 'Usuario y contrasena son requeridos.' });
  }

  try {
    const result = await pool.query(
      `SELECT u.id, u.username, u.email, u.password_hash, u.rol,
              u.nombre_completo,
              e.nombre AS nombre_empleado
       FROM usuarios u
       LEFT JOIN empleados e ON e.id = u.empleado_id
       WHERE LOWER(u.username) = $1 OR LOWER(u.email) = $1`,
      [identificador]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Credenciales incorrectas.' });
    }

    const user  = result.rows[0];
    const match = await bcrypt.compare(password, user.password_hash);
    if (!match) {
      return res.status(401).json({ error: 'Credenciales incorrectas.' });
    }

    req.session.userId    = user.id;
    req.session.username  = user.username;
    req.session.userEmail = user.email;
    req.session.userRol   = user.rol;
    req.session.userName  = user.nombre_completo || user.nombre_empleado || user.username;

    return res.json({
      success: true,
      user: {
        id:       user.id,
        username: user.username,
        email:    user.email,
        rol:      user.rol,
        nombre:   user.nombre_completo || user.nombre_empleado || user.username,
      },
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: 'Error interno al iniciar sesion.' });
  }
}

function logoutHandler(req, res) {
  if (!req.session) {
    res.clearCookie('connect.sid');
    return res.json({ success: true });
  }
  req.session.destroy((err) => {
    if (err) return res.status(500).json({ error: 'No se pudo cerrar la sesion.' });
    res.clearCookie('connect.sid');
    return res.json({ success: true });
  });
}

function meHandler(req, res) {
  if (!req.session || !req.session.userId) {
    return res.status(401).json({ error: 'Sin sesion activa.' });
  }
  return res.json({
    id:       req.session.userId,
    username: req.session.username,
    email:    req.session.userEmail,
    rol:      req.session.userRol,
    nombre:   req.session.userName,
  });
}

// -----------------------------------------------------------------------------
// Rutas montadas en /api/auth
// -----------------------------------------------------------------------------
router.post('/login',  loginHandler);
router.post('/logout', logoutHandler);
router.get('/me',      meHandler);

module.exports = router;
module.exports.loginHandler  = loginHandler;
module.exports.logoutHandler = logoutHandler;
module.exports.meHandler     = meHandler;
