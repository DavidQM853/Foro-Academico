const { Pool } = require('pg');
require('dotenv').config();

// Configuración de conexión
const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'foro_academico',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD  || 'admin123', 
});

// Limpieza antes de tests
beforeAll(async () => {
  console.log('🧹 Limpiando base de datos...');
  
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    await client.query('SET session_replication_role = replica');
    
    await client.query('TRUNCATE notificacion CASCADE');
    await client.query('TRUNCATE mensaje_chat CASCADE');
    await client.query('TRUNCATE usuario_canal CASCADE');
    await client.query('TRUNCATE canal_chat CASCADE');
    await client.query('TRUNCATE publicacion CASCADE');
    await client.query('TRUNCATE hilo CASCADE');
    await client.query('TRUNCATE foro CASCADE');
    await client.query('TRUNCATE categoria CASCADE');
    await client.query('TRUNCATE historial_validacion CASCADE');
    await client.query('TRUNCATE sesion_usuario CASCADE');
    await client.query('TRUNCATE usuario CASCADE');
    
    await client.query('SET session_replication_role = DEFAULT');
    await client.query('COMMIT');
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
});

// Cerrar conexión después de tests
afterAll(async () => {
  await pool.end();
});

// ============================================
// 1. PRUEBAS DE CONEXIÓN (Muy fácil)
// ============================================
describe('1. Conexión a Base de Datos', () => {
  
  test('Debe conectar a PostgreSQL', async () => {
    const result = await pool.query('SELECT NOW()');
    expect(result.rows).toBeDefined();
    expect(result.rows.length).toBe(1);
  });
  
  test('Debe tener las extensiones instaladas', async () => {
    const result = await pool.query(`
      SELECT extname FROM pg_extension 
      WHERE extname IN ('uuid-ossp', 'pgcrypto', 'unaccent')
    `);
    expect(result.rows.length).toBe(3);
  });
  
  test('Debe tener todas las tablas creadas', async () => {
    const result = await pool.query(`
      SELECT COUNT(*) as total FROM information_schema.tables 
      WHERE table_schema = 'public' 
      AND table_type = 'BASE TABLE'
    `);
    expect(parseInt(result.rows[0].total)).toBeGreaterThanOrEqual(12);
  });
  
});

// ============================================
// 2. PRUEBAS DE CONSTRAINTS (Fácil)
// ============================================
describe('2. Validaciones de Constraints', () => {
  
  test('Debe rechazar email no institucional', async () => {
    await expect(
      pool.query(`
        INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
        VALUES ($1, $2, $3, $4, $5, $6)
      `, ['Test', 'User', 'test@gmail.com', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'TEST001'])
    ).rejects.toThrow();
  });
  
  test('Debe aceptar email institucional', async () => {
    const result = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING id
    `, ['Juan', 'Pérez', 'test@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'TEST001']);
    
    expect(result.rows[0].id).toBeDefined();
  });
  
  test('Debe rechazar estudiante sin matrícula', async () => {
    await expect(
      pool.query(`
        INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario)
        VALUES ($1, $2, $3, $4, $5)
      `, ['Test', 'Student', 'student@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante'])
    ).rejects.toThrow();
  });
  
  test('Debe rechazar profesor sin cédula', async () => {
    await expect(
      pool.query(`
        INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario)
        VALUES ($1, $2, $3, $4, $5)
      `, ['Test', 'Teacher', 'teacher@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'profesor'])
    ).rejects.toThrow();
  });
  
  test('Debe rechazar email duplicado', async () => {
    // Primer usuario
    await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
      VALUES ($1, $2, $3, $4, $5, $6)
    `, ['User1', 'Test', 'duplicate@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'DUP001']);
    
    // Segundo usuario (debe fallar)
    await expect(
      pool.query(`
        INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
        VALUES ($1, $2, $3, $4, $5, $6)
      `, ['User2', 'Test', 'duplicate@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'DUP002'])
    ).rejects.toThrow();
  });
  
});

// ============================================
// 3. PRUEBAS DE TRIGGERS (Medio)
// ============================================
describe('3. Funcionamiento de Triggers', () => {
  
  test('Trigger debe asignar rol de estudiante automáticamente', async () => {
    const result = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING id, rol_id
    `, ['Estudiante', 'Test', 'estudiante1@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'EST001']);
    
    expect(result.rows[0].rol_id).toBe(1);
  });
  
  test('Trigger debe aprobar estudiantes automáticamente', async () => {
    const result = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING id, estado_validacion
    `, ['Estudiante', 'Auto', 'auto@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'estudiante', 'AUTO001']);
    
    expect(result.rows[0].estado_validacion).toBe('aprobado');
  });
  
  test('Trigger debe dejar profesores en estado pendiente', async () => {
    const result = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, cedula_profesional, telefono)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING id, estado_validacion
    `, ['Profesor', 'Test', 'profesor1@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'profesor', 'CED001', '6181234567']);
    
    expect(result.rows[0].estado_validacion).toBe('pendiente');
  });
  
  test('Trigger debe generar slug automáticamente para categoría', async () => {
    const admin = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id
    `, ['Admin', 'Test', 'admin@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'administrador']);
    
    const result = await pool.query(`
      INSERT INTO categoria (nombre, descripcion, orden, creado_por)
      VALUES ($1, $2, $3, $4)
      RETURNING slug
    `, ['Categoría con Acentós', 'Test', 1, admin.rows[0].id]);
    
    expect(result.rows[0].slug).toBe('categoria-con-acentos');
  });
  
  test('Trigger debe incrementar contador de hilos', async () => {
    const admin = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id
    `, ['Admin', 'Contador', 'admin2@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'administrador']);
    const adminId = admin.rows[0].id;
    
    const categoria = await pool.query(`
      INSERT INTO categoria (nombre, descripcion, orden, creado_por)
      VALUES ($1, $2, $3, $4)
      RETURNING id
    `, ['Cat Test', 'Desc', 1, adminId]);
    
    const foro = await pool.query(`
      INSERT INTO foro (categoria_id, nombre, descripcion, orden, creado_por)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id
    `, [categoria.rows[0].id, 'Foro Test', 'Desc', 1, adminId]);
    const foroId = foro.rows[0].id;
    
    // Crear hilo
    await pool.query(`
      INSERT INTO hilo (foro_id, titulo, autor_id)
      VALUES ($1, $2, $3)
    `, [foroId, 'Hilo de prueba con texto suficiente', adminId]);
    
    // Verificar contador
    const foroActualizado = await pool.query(
      'SELECT total_hilos FROM foro WHERE id = $1',
      [foroId]
    );
    
    expect(foroActualizado.rows[0].total_hilos).toBe(1);
  });
  
});

// ============================================
// 4. PRUEBAS DE FUNCIONES (Medio)
// ============================================
describe('4. Funciones de Base de Datos', () => {
  
  test('Función generar_slug debe funcionar correctamente', async () => {
    const result = await pool.query(
      "SELECT generar_slug('JavaScript & Node.js!') AS slug"
    );
    expect(result.rows[0].slug).toBe('javascript-nodejs');
  });
  
  test('Función sanitizar_html debe remover scripts', async () => {
    const result = await pool.query(
      "SELECT sanitizar_html('<p>Hola</p><script>alert(1)</script>') AS contenido"
    );
    expect(result.rows[0].contenido).not.toContain('<script>');
  });
  
  test('Función aprobar_profesor debe funcionar', async () => {
    // Crear admin
    const admin = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING id
    `, ['Admin', 'Func', 'admin3@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'administrador']);
    const adminId = admin.rows[0].id;
    
    // Crear profesor pendiente
    const profesor = await pool.query(`
      INSERT INTO usuario (nombre, apellido_paterno, email, password_hash, tipo_usuario, cedula_profesional, telefono)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING id
    `, ['Profesor', 'Func', 'profesor.func@cucep.edu.mx', '$2b$10$' + 'x'.repeat(53), 'profesor', 'CEDFUNC001', '6189999999']);
    const profesorId = profesor.rows[0].id;
    
    // Aprobar profesor usando la función
    await pool.query('SELECT aprobar_profesor($1, $2)', [profesorId, adminId]);
    
    // Verificar que fue aprobado
    const profesorActualizado = await pool.query(
      'SELECT estado_validacion FROM usuario WHERE id = $1',
      [profesorId]
    );
    
    expect(profesorActualizado.rows[0].estado_validacion).toBe('aprobado');
  });
  
});