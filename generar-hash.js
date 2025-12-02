<<<<<<< HEAD
const bcrypt = require('bcryptjs');

const usuarios = [
  'test@cucep.edu.mx',
  'estudiante1@cucep.edu.mx',
  'auto@cucep.edu.mx',
  'admin@cucep.edu.mx',
  'admin2@cucep.edu.mx',
  'admin3@cucep.edu.mx',
  'profesor.func@cucep.edu.mx'
];

(async () => {
  for (const email of usuarios) {
    const hash = await bcrypt.hash('admin123', 10);
    console.log(`UPDATE usuario SET password_hash = '${hash}' WHERE email = '${email}';`);
  }
})();
=======
const bcrypt = require('bcryptjs');

const usuarios = [
  { email: 'admin@cucep.edu.mx', password: 'admin123' },
  { email: 'juan.perez@cucep.edu.mx', password: 'admin123' },
  { email: 'maria.gonzalez@cucep.edu.mx', password: 'admin123' }
];

console.log('Generando hashes con bcryptjs...\n');

usuarios.forEach(usuario => {
  const hash = bcrypt.hashSync(usuario.password, 10);
  console.log(`-- ${usuario.email}`);
  console.log(`UPDATE usuario SET password_hash = '${hash}' WHERE email = '${usuario.email}';`);
  console.log('');
});

console.log('\n✅ Copia y ejecuta estos comandos en PostgreSQL');
>>>>>>> 6d814d70183d1267fbd6d3db424b10de567ab12b
