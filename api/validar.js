// Error con el código HTTP que debe responder la API
export class ErrorApi extends Error {
  constructor(estado, mensaje) {
    super(mensaje);
    this.estado = estado;
  }
}

const FORMATO_CODIGO = /^[A-Z]{3}-\d{3}$/; // ejemplo: LAP-014
const FORMATO_FECHA = /^\d{4}-\d{2}-\d{2}$/;

function esFecha(texto) {
  if (!FORMATO_FECHA.test(texto)) return false;
  const fecha = new Date(texto);
  // Descarta fechas inexistentes como 2026-02-30
  return !Number.isNaN(fecha.getTime()) && fecha.toISOString().startsWith(texto);
}

// Revisa los datos que llegan de la app antes de guardarlos
export function validarPrestamo(datos = {}) {
  const texto = (valor) => (typeof valor === 'string' ? valor.trim() : '');

  const prestamo = {
    equipo: texto(datos.equipo),
    codigo: texto(datos.codigo).toUpperCase(),
    estudiante: texto(datos.estudiante),
    fechaPrestamo: texto(datos.fechaPrestamo),
    fechaLimite: texto(datos.fechaLimite),
  };

  if (!prestamo.equipo) throw new ErrorApi(400, 'Ingrese el nombre del equipo');
  if (!FORMATO_CODIGO.test(prestamo.codigo)) {
    throw new ErrorApi(400, 'El código debe tener el formato LAP-014');
  }
  if (!prestamo.estudiante) throw new ErrorApi(400, 'Ingrese el estudiante');
  if (!esFecha(prestamo.fechaPrestamo) || !esFecha(prestamo.fechaLimite)) {
    throw new ErrorApi(400, 'Las fechas deben tener el formato AAAA-MM-DD');
  }
  if (prestamo.fechaLimite < prestamo.fechaPrestamo) {
    throw new ErrorApi(400, 'La fecha límite no puede ser anterior al préstamo');
  }
  return prestamo;
}
