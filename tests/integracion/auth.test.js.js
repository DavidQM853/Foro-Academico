// tests/integration/auth.test.js
const request = require('supertest');
const app = require('../../server');
const pool = require('../../config/bd');

// Mock de bcrypt y jwt
jest.mock('bcryptjs');
jest.mock('jsonwebtoken');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

describe('Auth Integration Tests', () => {
  beforeAll(async () => {
    // Limpiar y preparar datos de prueba
    await pool.query('DELETE FROM usuario WHERE email LIKE $1', ['test%@cucep.edu.mx']);
  });

  afterAll(async () => {
    // Limpiar después de las pruebas
    await pool.query('DELETE FROM usuario WHERE email LIKE $1', ['test%@cucep.edu.mx']);
    await pool.end();
  });

  describe('POST /api/auth/login', () => {
    test('login exitoso para estudiante', async () => {
      // Insertar usuario de prueba
      const passwordHash = bcrypt.hashSync('password123', 10);
      await pool.query(
        `INSERT INTO usuario 
         (nombre, apellido_paterno, email, password_hash, tipo_usuario, matricula, estado_validacion, estado_cuenta)
         VALUES ($1, $2, $3, $4, $5, $6, 'aprobado', 'activo')
         ON CONFLICT (email) DO NOTHING`,
        ['Test', 'User', 'test.estudiante@cucep.edu.mx', passwordHash, 'estudiante', 'TEST001']
      );

      bcrypt.compareSync.mockReturnValue(true);
      jwt.sign.mockReturnValue('fake-jwt-token');

      const response = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'test.estudiante@cucep.edu.mx',
          password: 'password123'
        });

      expect(response.status).toBe(200);
      expect(response.body.mensaje).toBe('Login exitoso');
      expect(response.body.token).toBe('fake-jwt-token');
      expect(response.body.usuario.email).toBe('test.estudiante@cucep.edu.mx');
    });

    test('login fallido con credenciales incorrectas', async () => {
      bcrypt.compareSync.mockReturnValue(false);

      const response = await request(app)
        .post('/api/auth/login')
        .send({
          email: 'inexistente@cucep.edu.mx',
          password: 'wrongpassword'
        });

      expect(response.status).toBe(401);
      expect(response.body.mensaje).toBe('Credenciales incorrectas');
    });

    test('login fallido sin email o password', async () => {
      const response = await request(app)
        .post('/api/auth/login')
        .send({ email: 'test@cucep.edu.mx' });

      expect(response.status).toBe(400);
      expect(response.body.mensaje).toBe('Email y contraseña son requeridos');
    });
  });

  describe('POST /api/auth/register', () => {
    test('registro exitoso de estudiante', async () => {
      bcrypt.hashSync.mockReturnValue('hashed-password');

      const response = await request(app)
        .post('/api/auth/register')
        .send({
          nombre: 'Nuevo',
          apellido_paterno: 'Estudiante',
          email: 'nuevo.estudiante@cucep.edu.mx',
          password: 'password123',
          tipo_usuario: 'estudiante',
          matricula: 'EST2024001'
        });

      expect(response.status).toBe(201);
      expect(response.body.mensaje).toBe('Usuario registrado exitosamente');
      expect(response.body.usuario.email).toBe('nuevo.estudiante@cucep.edu.mx');
    });

    test('registro fallido con email no institucional', async () => {
      const response = await request(app)
        .post('/api/auth/register')
        .send({
          nombre: 'Error',
          apellido_paterno: 'Test',
          email: 'test@gmail.com',
          password: 'password123',
          tipo_usuario: 'estudiante',
          matricula: 'ERROR001'
        });

      expect(response.status).toBe(400);
      expect(response.body.mensaje).toBe('Solo se permiten correos institucionales @cucep.edu.mx');
    });
  });
});