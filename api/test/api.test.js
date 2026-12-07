import assert from 'node:assert/strict';
import { after, before, describe, test } from 'node:test';

import { crearApp } from '../app.js';
import { abrirBaseDeDatos } from '../db.js';

describe('API de préstamos', () => {
  let servidor;
  let url;

  const nuevo = {
    equipo: 'Laptop Lenovo',
    codigo: 'lap-001',
    estudiante: 'Ana Torres',
    fechaPrestamo: '2026-12-01',
    fechaLimite: '2026-12-05',
  };

  // Cada ejecución usa una base de datos en memoria, sin tocar la real
  before(async () => {
    servidor = crearApp(abrirBaseDeDatos(':memory:')).listen(0);
    await new Promise((listo) => servidor.once('listening', listo));
    url = `http://localhost:${servidor.address().port}/api/prestamos`;
  });

  after(() => servidor.close());

  const enviar = (metodo, ruta = '', cuerpo) =>
    fetch(url + ruta, {
      method: metodo,
      headers: { 'content-type': 'application/json' },
      body: cuerpo && JSON.stringify(cuerpo),
    });

  test('POST crea un préstamo y responde 201', async () => {
    const respuesta = await enviar('POST', '', nuevo);
    assert.equal(respuesta.status, 201);
    assert.equal((await respuesta.json()).codigo, 'LAP-001');
  });

  test('GET lista los préstamos registrados', async () => {
    const lista = await (await enviar('GET')).json();
    assert.equal(lista.length, 1);
    assert.equal(lista[0].devuelto, false);
  });

  test('POST rechaza un equipo que ya está prestado (409)', async () => {
    const respuesta = await enviar('POST', '', { ...nuevo, estudiante: 'Luis Ramos' });
    assert.equal(respuesta.status, 409);
    assert.match((await respuesta.json()).mensaje, /ya está prestado/);
  });

  test('POST rechaza datos inválidos (400)', async () => {
    const casos = [
      { ...nuevo, equipo: '  ' },
      { ...nuevo, codigo: '123' },
      { ...nuevo, fechaLimite: '2026-02-30' },
      { ...nuevo, fechaLimite: '2026-11-01' },
    ];
    for (const caso of casos) {
      assert.equal((await enviar('POST', '', caso)).status, 400);
    }
  });

  test('PUT actualiza los datos', async () => {
    const respuesta = await enviar('PUT', '/1', { ...nuevo, estudiante: 'Rosa Diaz' });
    assert.equal(respuesta.status, 200);
    assert.equal((await respuesta.json()).estudiante, 'Rosa Diaz');
  });

  test('PATCH registra la devolución y libera el equipo', async () => {
    const respuesta = await enviar('PATCH', '/1/devolucion');
    assert.equal((await respuesta.json()).devuelto, true);
    assert.equal((await enviar('PATCH', '/1/devolucion')).status, 409);
    assert.equal((await enviar('POST', '', nuevo)).status, 201);
  });

  test('DELETE elimina y luego responde 404', async () => {
    assert.equal((await enviar('DELETE', '/1')).status, 204);
    assert.equal((await enviar('GET', '/1')).status, 404);
  });
});
