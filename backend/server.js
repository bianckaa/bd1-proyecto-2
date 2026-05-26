require('dotenv').config();
const express  = require('express');
const session  = require('express-session');
const bcrypt   = require('bcrypt');
const pool     = require('./db');
const { sequelize } = require('./models');
const { requireAuth, loginRequired } = require('./middleware/auth');

const app  = express();
const PORT = process.env.PORT || 3000;

// =============================================================================
// Middlewares globales
// =============================================================================
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use(session({
  secret:            process.env.SESSION_SECRET || 'dev_secret_change_me',
  resave:            false,
  saveUninitialized: false,
  cookie: {
    httpOnly: true,
    maxAge:   8 * 60 * 60 * 1000,   // 8 horas
  },
}));

// =============================================================================
// Rutas de autenticacion
// =============================================================================
const authRoutes = require('./routes/auth');
app.use('/api/auth', authRoutes);

// Convenience top-level routes (proxy desde nginx)
//   GET  /login  -> redirige al formulario estatico
//   POST /login  -> alias de /api/auth/login (mismo loginHandler)
//   GET  /logout -> destruye sesion y redirige al formulario
app.get('/login',  (_req, res) => res.redirect('/index.html'));
app.post('/login', authRoutes.loginHandler);
app.get('/logout', (req, res) => {
  if (!req.session) return res.redirect('/index.html');
  req.session.destroy(() => {
    res.clearCookie('connect.sid');
    res.redirect('/index.html');
  });
});

// =============================================================================
// Rutas de la aplicacion con control de rol (matriz de seguridad)
//   /dashboard    -> todos los autenticados
//   /productos    -> admin, gerente, vendedor, bodeguero
//   /categorias   -> admin, gerente, bodeguero
//   /proveedores  -> admin, gerente, bodeguero
//   /clientes     -> admin, gerente, vendedor
//   /empleados    -> admin, gerente
//   /ventas       -> admin, gerente, vendedor
//   /reportes     -> admin, gerente, auditor
//   /usuarios     -> admin
//   /stock        -> admin, bodeguero
// =============================================================================
const R = {
  admin:     'rol_admin',
  gerente:   'rol_gerente',
  vendedor:  'rol_vendedor',
  bodeguero: 'rol_bodeguero',
  auditor:   'rol_auditor',
};

app.use('/api/productos',
  loginRequired([R.admin, R.gerente, R.vendedor, R.bodeguero]),
  require('./routes/productos'));

app.use('/api/categorias',
  loginRequired([R.admin, R.gerente, R.bodeguero]),
  require('./routes/categorias'));

app.use('/api/proveedores',
  loginRequired([R.admin, R.gerente, R.bodeguero]),
  require('./routes/proveedores'));

app.use('/api/clientes',
  loginRequired([R.admin, R.gerente, R.vendedor]),
  require('./routes/clientes'));

app.use('/api/empleados',
  loginRequired([R.admin, R.gerente]),
  require('./routes/empleados'));

app.use('/api/ventas',
  loginRequired([R.admin, R.gerente, R.vendedor]),
  require('./routes/ventas'));

app.use('/api/reportes',
  loginRequired([R.admin, R.gerente, R.auditor]),
  require('./routes/reportes'));

app.use('/api/usuarios',
  loginRequired([R.admin]),
  require('./routes/usuarios'));

app.use('/api/stock',
  loginRequired([R.admin, R.bodeguero]),
  require('./routes/stock'));

// /api/dashboard/resumen  — invoca sp_dashboard_resumen()
app.get('/api/dashboard/resumen', requireAuth, async (_req, res) => {
  try {
    const rows = await sequelize.query(
      `SELECT * FROM sp_dashboard_resumen()`,
      { type: sequelize.QueryTypes.SELECT }
    );
    res.json(rows[0] || {});
  } catch (err) {
    const msg = err.original ? err.original.message : err.message;
    res.status(500).json({ error: msg });
  }
});

// /api/dashboard simple stub para validar sesion
app.get('/api/dashboard', requireAuth, (req, res) => res.json({
  ok: true,
  user: {
    id:       req.session.userId,
    username: req.session.username,
    rol:      req.session.userRol,
  },
}));

// Health-check publico
app.get('/api/health', (_req, res) => res.json({ status: 'ok' }));

// =============================================================================
// Manejador de errores global
// =============================================================================
// eslint-disable-next-line no-unused-vars
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(err.status || 500).json({
    error: err.message || 'Error interno del servidor',
  });
});

// =============================================================================
// Inicializacion: asegurar usuario admin de respaldo
// =============================================================================
async function ensureAdminUser() {
  try {
    const { rows } = await pool.query('SELECT COUNT(*)::int AS n FROM usuarios');
    if (rows[0].n > 0) {
      console.log(`Usuarios en BD: ${rows[0].n} (seed_users.sql ya aplicado).`);
      return;
    }
    const hash = await bcrypt.hash('Admin123!', 10);
    await pool.query(`
      INSERT INTO usuarios (username, email, password_hash, nombre_completo, rol)
      VALUES ('admin', 'admin@tienda.gt', $1, 'Administrador del Sistema', 'rol_admin')
      ON CONFLICT (username) DO NOTHING
    `, [hash]);
    console.log('Usuario admin de respaldo creado: admin / Admin123!');
  } catch (err) {
    console.warn('No se pudo verificar/crear usuario admin:', err.message);
  }
}

// =============================================================================
// Arranque
// =============================================================================
app.listen(PORT, async () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
  try {
    await sequelize.authenticate();
    console.log('Sequelize conectado a PostgreSQL.');
  } catch (err) {
    console.error('No se pudo conectar Sequelize a la base de datos:', err.message);
  }
  await ensureAdminUser();
});
