
const request = require('supertest');
const app = require('../../server');

describe('Foros Integration Tests', () => {
  test('GET /api/foros retorna lista de foros', async () => {
    const response = await request(app)
      .get('/api/foros')
      .expect('Content-Type', /json/)
      .expect(200);

    expect(Array.isArray(response.body)).toBe(true);
    expect(response.body.length).toBeGreaterThan(0);
    expect(response.body[0]).toHaveProperty('id');
    expect(response.body[0]).toHaveProperty('titulo');
  });

  test('GET /api/foros/:id retorna foro específico', async () => {
    const response = await request(app)
      .get('/api/foros/1')
      .expect(200);

    expect(response.body).toHaveProperty('id', 1);
    expect(response.body).toHaveProperty('titulo');
  });

  test('GET /api/foros/:id con ID inexistente retorna 404', async () => {
    const response = await request(app)
      .get('/api/foros/999')
      .expect(404);

    expect(response.body).toHaveProperty('mensaje', 'Foro no encontrado');
  });

  test('POST /api/foros crea nuevo foro', async () => {
    const nuevoForo = {
      titulo: 'Foro de Prueba',
      descripcion: 'Descripción del foro de prueba'
    };

    const response = await request(app)
      .post('/api/foros')
      .send(nuevoForo)
      .expect('Content-Type', /json/)
      .expect(201);

    expect(response.body).toHaveProperty('id');
    expect(response.body.titulo).toBe(nuevoForo.titulo);
    expect(response.body.descripcion).toBe(nuevoForo.descripcion);
  });

  test('POST /api/foros sin título retorna error', async () => {
    const response = await request(app)
      .post('/api/foros')
      .send({ descripcion: 'Sin título' })
      .expect(400);

    expect(response.body).toHaveProperty('mensaje');
  });
});