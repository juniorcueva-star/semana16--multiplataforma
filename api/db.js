import { DatabaseSync } from 'node:sqlite';

// Crea la base de datos SQLite que usa la API
export function abrirBaseDeDatos(ruta) {
  const db = new DatabaseSync(ruta);
  db.exec(`
    CREATE TABLE IF NOT EXISTS prestamos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      equipo TEXT NOT NULL,
      codigo TEXT NOT NULL,
      estudiante TEXT NOT NULL,
      fechaPrestamo TEXT NOT NULL,
      fechaLimite TEXT NOT NULL,
      devuelto INTEGER NOT NULL DEFAULT 0,
      fechaDevolucion TEXT
    );

    -- Regla del laboratorio: un equipo no puede estar prestado dos veces a la vez
    CREATE UNIQUE INDEX IF NOT EXISTS un_prestamo_activo
      ON prestamos (codigo) WHERE devuelto = 0;
  `);
  return db;
}
