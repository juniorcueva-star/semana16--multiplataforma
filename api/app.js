import express from 'express';

import { ErrorApi, validarPrestamo } from './validar.js';

// Fecha de hoy en formato AAAA-MM-DD (hora local)
export const hoy = () => new Date().toLocaleDateString('sv-SE');

export function crearApp(db, { mostrarPeticiones = false } = {}) {
  const app = express();
  app.use(express.json());

  // Muestra en la consola cada petición que hace el celular
  if (mostrarPeticiones) {
    app.use((req, res, next) => {
      res.on('finish', () => console.log(`${req.method} ${req.originalUrl} -> ${res.statusCode}`));
      next();
    });
  }

  const aJson = (fila) => ({ ...fila, devuelto: fila.devuelto === 1 });

  function buscar(id) {
    const fila = db.prepare('SELECT * FROM prestamos WHERE id = ?').get(Number(id));
    if (!fila) throw new ErrorApi(404, 'El préstamo no existe');
    return aJson(fila);
  }

  // READ: lista (primero los pendientes, por fecha límite)
  app.get('/api/prestamos', (req, res) => {
    const filas = db.prepare('SELECT * FROM prestamos ORDER BY devuelto, fechaLimite, id').all();
    res.json(filas.map(aJson));
  });

  // READ: un solo préstamo
  app.get('/api/prestamos/:id', (req, res) => {
    res.json(buscar(req.params.id));
  });

  // CREATE
  app.post('/api/prestamos', (req, res) => {
    const p = validarPrestamo(req.body);
    const { lastInsertRowid } = db
      .prepare(
        `INSERT INTO prestamos (equipo, codigo, estudiante, fechaPrestamo, fechaLimite)
         VALUES (?, ?, ?, ?, ?)`, // los "?" evitan la inyección SQL
      )
      .run(p.equipo, p.codigo, p.estudiante, p.fechaPrestamo, p.fechaLimite);
    res.status(201).json(buscar(lastInsertRowid));
  });

  // UPDATE
  app.put('/api/prestamos/:id', (req, res) => {
    const { id } = buscar(req.params.id);
    const p = validarPrestamo(req.body);
    db.prepare(
      `UPDATE prestamos
       SET equipo = ?, codigo = ?, estudiante = ?, fechaPrestamo = ?, fechaLimite = ?
       WHERE id = ?`,
    ).run(p.equipo, p.codigo, p.estudiante, p.fechaPrestamo, p.fechaLimite, id);
    res.json(buscar(id));
  });

  // UPDATE parcial: registra la devolución del equipo
  app.patch('/api/prestamos/:id/devolucion', (req, res) => {
    const prestamo = buscar(req.params.id);
    if (prestamo.devuelto) throw new ErrorApi(409, 'El equipo ya fue devuelto');
    db.prepare('UPDATE prestamos SET devuelto = 1, fechaDevolucion = ? WHERE id = ?').run(
      hoy(),
      prestamo.id,
    );
    res.json(buscar(prestamo.id));
  });

  // DELETE
  app.delete('/api/prestamos/:id', (req, res) => {
    const { id } = buscar(req.params.id);
    db.prepare('DELETE FROM prestamos WHERE id = ?').run(id);
    res.status(204).end();
  });

  // Convierte cualquier error en una respuesta JSON con su mensaje
  app.use((error, req, res, next) => {
    let estado = error.estado ?? error.status ?? 500;
    let mensaje = error.message;

    if (error.message.includes('UNIQUE constraint failed')) {
      estado = 409;
      mensaje = `El equipo ${req.body.codigo.trim().toUpperCase()} ya está prestado`;
    } else if (error.type === 'entity.parse.failed') {
      mensaje = 'El cuerpo no es un JSON válido';
    } else if (estado === 500) {
      console.error(error);
      mensaje = 'Error interno del servidor';
    }

    res.status(estado).json({ mensaje });
  });

  return app;
}
