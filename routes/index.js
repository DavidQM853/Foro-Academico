<<<<<<< HEAD
const express = require('express');
const router = express.Router();

const forosRoutes = require('./foros');
const authRouter = require('./auth');
const usuariosRouter = require('./usuarios');
const categoriasRouter = require('./categorias');

// Rutas principales
router.get('/test', (req, res) => res.json({ mensaje: "API funcionando" }));

router.use('/foros', forosRoutes);
router.use('/auth', authRouter);
router.use('/usuarios', usuariosRouter);
router.use('/categorias', categoriasRouter);

module.exports = router;
=======
// routes/index.js
const express = require('express');
const router = express.Router();
const forosRoutes = require('./foros');
const authRouter = require('./auth');

// Ruta de prueba
router.get('/test', (req, res) => {
  res.json({ mensaje: "La API funciona correctamente" });
});

// Rutas principales
router.use('/', forosRoutes);
router.use('/auth', authRouter);

module.exports = router;
>>>>>>> 6d814d70183d1267fbd6d3db424b10de567ab12b
