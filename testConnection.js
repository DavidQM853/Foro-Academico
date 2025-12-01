require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'foro_academico',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'admin123',
});

(async () => {
  try {
    const res = await pool.query('SELECT NOW()');
    console.log(' Conexión exitosa a PostgreSQL:', res.rows[0]);
  } catch (err) {
    console.error(' Error de conexión:', err.message);
  } finally {
    pool.end();
  }
})();
