<<<<<<< HEAD
const express = require('express');
const app = express();
const rutas = require('./routes/index.js');
const path = require('path');

// Silenciar dotenv
process.env.DOTENV_CONFIG_QUIET = 'true';
require('dotenv').config({ silent: true });

app.use(express.json());

// Servir archivos estáticos CORRECTAMENTE
app.use(express.static('public'));

// Middleware de logging
app.use((req, res, next) => {
  console.log(`📦 ${req.method} ${req.url}`);
  next();
});

// Ruta principal
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// API routes
app.use('/api', rutas);

// 👇 RUTAS ESPECÍFICAS PARA CADA PÁGINA HTML
const pages = [
  'login',
  'registro', 
  'inicio',
  'foro',
  'canal',
  'categoria_foro',
  'publicacion_de_foro',
  'dashboard_admin',
  'gestion_usuarios_admin',
  'gestion_canales_admin',
  'gestion_publicaciones_admin',
  'config_sistema_admin'
];

pages.forEach(page => {
  app.get(`/${page}`, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', `${page}.html`));
  });
  console.log(`✅ Ruta registrada: /${page}`);
});

// Para cualquier otra ruta, servir index.html
app.use((req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`
  ====================================
  🚀 SERVIDOR INICIADO
  📍 http://localhost:${PORT}
  📂 Archivos: ./public/
  ====================================
  `);
=======
const express = require('express');
const app = express();
const rutas = require('./routes/index.js');

app.use(express.json());


app.use((req, res, next) => {
  console.log(` ${req.method} ${req.url}`);
  next();
});


app.get('/', (req, res) => {
  res.json({ 
    mensaje: "Servidor funcionando correctamente",
    endpoints: [
      "GET /api/test",
      "GET /api/foros",
      "POST /api/foros",
      "GET /api/foros/:id"
    ]
  });
});


app.use('/api', rutas);

const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Servidor corriendo en http://localhost:3000`);
  console.log('Endpoints disponibles:');
  console.log('  - http://localhost:3000/');
  console.log('  - http://localhost:3000/api/test');
  console.log('  - http://localhost:3000/api/foros');
>>>>>>> 6d814d70183d1267fbd6d3db424b10de567ab12b
});