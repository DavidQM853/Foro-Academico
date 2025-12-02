cat > tests/setup/jest.setup.js << 'EOF'
// Configuración global de Jest para Foro Académico
require('dotenv').config({ path: '.env.test' });

// Configurar entorno de test
process.env.NODE_ENV = 'test'

// Configurar timezone
process.env.TZ = 'UTC';

// Configurar console para tests
global.console = {
  ...console,
  log: jest.fn(),
  error: jest.fn(),
  warn: jest.fn(),
  info: jest.fn(),
  debug: jest.fn()
};

// Configurar timeout
jest.setTimeout(30000);

// Variables de entorno específicas para tests
process.env.JWT_SECRET = 'test-jwt-secret-key-1234567890';
process.env.DB_TEST_NAME = 'foro_academico_test';

// Limpiar mocks después de cada test
afterEach(() => {
  jest.clearAllMocks();
});
EOF
