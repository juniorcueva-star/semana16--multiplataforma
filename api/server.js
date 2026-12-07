import { fileURLToPath } from 'node:url';

import { crearApp } from './app.js';
import { abrirBaseDeDatos } from './db.js';

const db = abrirBaseDeDatos(fileURLToPath(new URL('prestamos.db', import.meta.url)));
cargarEjemplos(db);

const PUERTO = process.env.PORT ?? 3001;

// 0.0.0.0 permite que también se conecte un celular de la misma red
crearApp(db, { mostrarPeticiones: true }).listen(PUERTO, '0.0.0.0', (error) => {
  if (error) throw error;
  console.log(`API lista en http://localhost:${PUERTO}/api/prestamos`);
});

// Datos de ejemplo, solo cuando la tabla está vacía
function cargarEjemplos(db) {
  const { total } = db.prepare('SELECT COUNT(*) AS total FROM prestamos').get();
  if (total > 0) return;

  // Fecha relativa a hoy, así siempre hay un préstamo vencido
  const dia = (desfase) => {
    const fecha = new Date();
    fecha.setDate(fecha.getDate() + desfase);
    return fecha.toLocaleDateString('sv-SE');
  };

  const insertar = db.prepare(
    `INSERT INTO prestamos
     (equipo, codigo, estudiante, fechaPrestamo, fechaLimite, devuelto, fechaDevolucion)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
  );
  insertar.run('Laptop Lenovo ThinkPad', 'LAP-014', 'Ana Torres', dia(-6), dia(-2), 0, null);
  insertar.run('Router Cisco 2901', 'ROU-003', 'Luis Ramos', dia(-1), dia(3), 0, null);
  insertar.run('Kit Arduino Uno', 'ARD-008', 'Maria Flores', dia(-10), dia(-5), 1, dia(-6));
}
