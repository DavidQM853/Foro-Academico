// config/bd.js
const sqlite3 = require('sqlite3').verbose();
const path = require('path');

// Crear conexión a SQLite
const dbPath = process.env.DB_PATH || path.join(__dirname, '../foro.db');
const db = new sqlite3.Database(dbPath, sqlite3.OPEN_READWRITE | sqlite3.OPEN_CREATE, (err) => {
  if (err) {
    console.error('❌ Error conectando a SQLite:', err.message);
  } else {
    console.log(`✅ Conectado a SQLite: ${dbPath}`);
    
    // Habilitar foreign keys
    db.run('PRAGMA foreign_keys = ON');
    db.run('PRAGMA journal_mode = WAL');
  }
});

// Función para ejecutar consultas
const query = (sql, params = []) => {
  return new Promise((resolve, reject) => {
    if (sql.trim().toUpperCase().startsWith('SELECT')) {
      db.all(sql, params, (err, rows) => {
        if (err) {
          reject(err);
        } else {
          resolve({ rows });
        }
      });
    } else {
      db.run(sql, params, function(err) {
        if (err) {
          reject(err);
        } else {
          resolve({ 
            rows: [{ id: this.lastID, changes: this.changes }],
            rowCount: this.changes
          });
        }
      });
    }
  });
};

// Inicializar base de datos con schema
const initDB = async () => {
  try {
    // Ejecutar schema SQL adaptado para SQLite
    const schema = require('fs').readFileSync(
      path.join(__dirname, '../foro_academico.sql'), 
      'utf8'
    );
    
    // Adaptar SQL de PostgreSQL a SQLite
    const sqliteSchema = schema
      .replace(/SERIAL PRIMARY KEY/gi, 'INTEGER PRIMARY KEY AUTOINCREMENT')
      .replace(/SMALLINT/gi, 'INTEGER')
      .replace(/TIMESTAMP WITH TIME ZONE/gi, 'DATETIME')
      .replace(/TIMESTAMP\([0-9]\)/gi, 'DATETIME')
      .replace(/VARCHAR\(([0-9]+)\)/gi, 'TEXT')
      .replace(/TEXT\s*NOT NULL/gi, 'TEXT NOT NULL')
      .replace(/INET/gi, 'TEXT')
      .replace(/UUID/gi, 'TEXT')
      .replace(/CREATE TYPE.*;/gi, '')
      .replace(/CREATE EXTENSION.*;/gi, '')
      .replace(/CREATE FUNCTION.*\$\$.*\$\$/gis, '')
      .replace(/CREATE TRIGGER.*EXECUTE FUNCTION.*;/gi, '')
      .replace(/ALTER TABLE.*OWNER TO.*;/gi, '')
      .replace(/SET.*;/gi, '')
      .replace(/--.*\n/gi, '\n')
      .replace(/\$\$.*\$\$/gis, '')
      .replace(/CREATE OR REPLACE VIEW/g, 'CREATE VIEW IF NOT EXISTS')
      .replace(/CREATE VIEW/g, 'CREATE VIEW IF NOT EXISTS');
    
    // Ejecutar en bloques
    const statements = sqliteSchema.split(';').filter(stmt => stmt.trim());
    
    for (const stmt of statements) {
      if (stmt.trim()) {
        try {
          await query(stmt + ';');
        } catch (err) {
          console.warn(`⚠️  Skipping statement: ${err.message}`);
        }
      }
    }
    
    console.log('✅ Base de datos SQLite inicializada');
  } catch (error) {
    console.error('❌ Error inicializando DB:', error.message);
  }
};

// Ejecutar inicialización si estamos en desarrollo
if (process.env.NODE_ENV !== 'test') {
  setTimeout(() => initDB(), 1000);
}

module.exports = {
  query,
  initDB,
  close: () => new Promise((resolve, reject) => {
    db.close((err) => {
      if (err) reject(err);
      else resolve();
    });
  })
};