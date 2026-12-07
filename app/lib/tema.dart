import 'package:cupertino_ui/cupertino_ui.dart';

import 'models/prestamo.dart';

// Colores del modo oscuro de iOS
const colorTarjeta = Color(0xFF1C1C1E);
const colorTextoGris = Color(0xFF8E8E93);
const colorAzul = Color(0xFF0A84FF);
const colorVerde = Color(0xFF30D158);
const colorNaranja = Color(0xFFFF9F0A);
const colorRojo = Color(0xFFFF453A);

const tema = CupertinoThemeData(
  brightness: Brightness.dark,
  primaryColor: colorAzul,
  scaffoldBackgroundColor: Color(0xFF000000),
);

/// Cada estado tiene su color, nombre e icono.
extension EstiloEstado on EstadoPrestamo {
  Color get color => switch (this) {
    EstadoPrestamo.prestado => colorNaranja,
    EstadoPrestamo.vencido => colorRojo,
    EstadoPrestamo.devuelto => colorVerde,
  };

  String get plural => switch (this) {
    EstadoPrestamo.prestado => 'Prestados',
    EstadoPrestamo.vencido => 'Vencidos',
    EstadoPrestamo.devuelto => 'Devueltos',
  };

  IconData get icono => switch (this) {
    EstadoPrestamo.prestado => CupertinoIcons.clock_fill,
    EstadoPrestamo.vencido => CupertinoIcons.exclamationmark_triangle_fill,
    EstadoPrestamo.devuelto => CupertinoIcons.checkmark_alt,
  };
}
