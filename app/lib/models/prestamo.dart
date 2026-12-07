enum EstadoPrestamo { prestado, vencido, devuelto }

/// Préstamo de un equipo del laboratorio.
class Prestamo {
  const Prestamo({
    this.id,
    required this.equipo,
    required this.codigo,
    required this.estudiante,
    required this.fechaPrestamo,
    required this.fechaLimite,
    this.devuelto = false,
    this.fechaDevolucion,
  });

  final int? id; // null mientras la API no lo haya guardado
  final String equipo;
  final String codigo;
  final String estudiante;
  final DateTime fechaPrestamo;
  final DateTime fechaLimite;
  final bool devuelto;
  final DateTime? fechaDevolucion;

  /// El estado no se guarda: se calcula con la fecha de hoy.
  EstadoPrestamo estado(DateTime hoy) {
    if (devuelto) return EstadoPrestamo.devuelto;
    return diasDeAtraso(hoy) > 0
        ? EstadoPrestamo.vencido
        : EstadoPrestamo.prestado;
  }

  int diasDeAtraso(DateTime hoy) => DateTime.utc(hoy.year, hoy.month, hoy.day)
      .difference(
        DateTime.utc(fechaLimite.year, fechaLimite.month, fechaLimite.day),
      )
      .inDays;

  /// Convierte el JSON de la API en un objeto.
  factory Prestamo.fromJson(Map<String, dynamic> json) => Prestamo(
    id: json['id'] as int,
    equipo: json['equipo'] as String,
    codigo: json['codigo'] as String,
    estudiante: json['estudiante'] as String,
    fechaPrestamo: DateTime.parse(json['fechaPrestamo'] as String),
    fechaLimite: DateTime.parse(json['fechaLimite'] as String),
    devuelto: json['devuelto'] as bool,
    fechaDevolucion: DateTime.tryParse(
      json['fechaDevolucion'] as String? ?? '',
    ),
  );

  /// Solo se envían los campos que el usuario puede editar.
  Map<String, dynamic> toJson() => {
    'equipo': equipo,
    'codigo': codigo,
    'estudiante': estudiante,
    'fechaPrestamo': fechaIso(fechaPrestamo),
    'fechaLimite': fechaIso(fechaLimite),
  };
}

String _dos(int n) => n.toString().padLeft(2, '0');

/// Formato que usa la API: 2026-12-07
String fechaIso(DateTime f) => '${f.year}-${_dos(f.month)}-${_dos(f.day)}';

/// Formato que se muestra en pantalla: 07/12/2026
String fechaCorta(DateTime f) => '${_dos(f.day)}/${_dos(f.month)}/${f.year}';
