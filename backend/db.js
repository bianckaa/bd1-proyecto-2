const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  host:     process.env.DB_HOST     || 'localhost',
  port:     process.env.DB_PORT     || 5432,
  database: process.env.DB_NAME     || 'tienda_db',
  user:     process.env.DB_USER     || 'proy2',
  password: process.env.DB_PASSWORD || 'secret',
});

pool.on('error', (err) => {
  console.error('Error inesperado en cliente del pool de PostgreSQL:', err);
});

module.exports = pool;
