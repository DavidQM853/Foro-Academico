const rolesController = require('../../controllers/rolesController');

// Mock de pool
jest.mock('../../config/bd', () => ({
  query: jest.fn()
}));

const pool = require('../../config/bd');

describe('Roles Controller', () => {
  let req, res;

  beforeEach(() => {
    req = {};
    res = {
      json: jest.fn(),
      status: jest.fn(() => res)
    };
    jest.clearAllMocks();
  });

  test('obtenerRoles retorna lista de roles exitosamente', async () => {
    const mockRoles = [
      { id: 1, nombre: 'Estudiante' },
      { id: 2, nombre: 'Profesor' }
    ];

    pool.query.mockResolvedValue({ rows: mockRoles });

    await rolesController.obtenerRoles(req, res);

    expect(pool.query).toHaveBeenCalledWith('SELECT * FROM rol ORDER BY id');
    expect(res.json).toHaveBeenCalledWith(mockRoles);
  });

  test('obtenerRoles maneja errores de base de datos', async () => {
    const consoleSpy = jest.spyOn(console, 'error').mockImplementation();
    pool.query.mockRejectedValue(new Error('Error de conexión'));

    await rolesController.obtenerRoles(req, res);

    expect(consoleSpy).toHaveBeenCalledWith('Error al obtener roles:', expect.any(Error));
    expect(res.status).toHaveBeenCalledWith(500);
    expect(res.json).toHaveBeenCalledWith({ mensaje: 'Error interno del servidor' });
    
    consoleSpy.mockRestore();
  });
});