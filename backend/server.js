require('dotenv').config();
const express  = require('express');
const session  = require('express-session');
const bcrypt   = require('bcrypt');
const pool     = require('./db');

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
// Rutas
// =============================================================================
app.use('/api/auth',        require('./routes/auth'));
app.use('/api/productos',   require('./routes/productos'));
app.use('/api/categorias',  require('./routes/categorias'));
app.use('/api/proveedores', require('./routes/proveedores'));
app.use('/api/clientes',    require('./routes/clientes'));
app.use('/api/empleados',   require('./routes/empleados'));
app.use('/api/ventas',      require('./routes/ventas'));
app.use('/api/reportes',    require('./routes/reportes'));

// Health-check simple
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
// Inicializacion: asegurar usuario admin por defecto
// =============================================================================
async function ensureAdminUser() {
  try {
    const hash = await bcrypt.hash('admin123', 10);
    await pool.query(`
      INSERT INTO usuarios (email, password_hash, rol)
      VALUES ('admin@tienda.gt', $1, 'admin')
      ON CONFLICT (email) DO NOTHING
    `, [hash]);
    console.log('Usuario admin listo: admin@tienda.gt / admin123');
  } catch (err) {
    console.warn('No se pudo crear el usuario admin (puede que ya exista):', err.message);
  }
}

// =============================================================================
// Arranque
// =============================================================================
app.listen(PORT, async () => {
  console.log(`Servidor corriendo en http://localhost:${PORT}`);
  await ensureAdminUser();
});
