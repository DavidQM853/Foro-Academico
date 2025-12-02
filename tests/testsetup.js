// tests/setup.js
const { newDb } = require('pg-mem');
const fs = require('fs');
const path = require('path');

// Configurar base de datos en memoria para pruebas
const setupTestDB = () => {
  const db = newDb();
  
  // Ejecutar schema SQL
  const schemaSQL = fs.readFileSync(
    path.join(__dirname, '../foro_academico.sql'), 
    'utf8'
  );
  
  // Limpiar restricciones problemáticas
  const cleanSQL = schemaSQL
    .replace(/\\restrict.*\n/g, '')
    .replace(/\\unrestrict.*\n/g, '')
    .replace(/OWNER TO postgres/g, '')
    .replace(/SET .*;/g, '')
    .replace(/--.*\n/g, '');
  
  db.public.none(cleanSQL);
  
  return db;
};

global.testDB = setupTestDB();