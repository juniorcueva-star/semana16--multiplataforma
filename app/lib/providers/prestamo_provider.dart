import 'package:flutter/foundation.dart';

import '../models/prestamo.dart';
import '../services/prestamo_api.dart';

/// Estado de la app: conecta las pantallas con la API.
class PrestamoProvider extends ChangeNotifier {
  PrestamoProvider(this._api);

  final PrestamoApi _api;
  List<Prestamo> _prestamos = [];
  String _busqueda = '';

  bool cargando = true;
  String? error; // mensaje cuando no se puede leer la API
  EstadoPrestamo? filtro; // null muestra todos

  bool get sinDatos => _prestamos.isEmpty;

  /// Lista que se ve en pantalla según la búsqueda y la tarjeta elegida.
  List<Prestamo> get visibles {
    final hoy = DateTime.now();
    return _prestamos.where((p) {
      final coincide = '${p.equipo} ${p.codigo} ${p.estudiante}'
          .toLowerCase()
          .contains(_busqueda);
      return coincide && (filtro == null || p.estado(hoy) == filtro);
    }).toList();
  }

  int contar(EstadoPrestamo estado) {
    final hoy = DateTime.now();
    return _prestamos.where((p) => p.estado(hoy) == estado).length;
  }

  void buscar(String texto) {
    _busqueda = texto.trim().toLowerCase();
    notifyListeners();
  }

  // Tocar la misma tarjeta otra vez quita el filtro
  void filtrar(EstadoPrestamo estado) {
    filtro = filtro == estado ? null : estado;
    notifyListeners();
  }

  Future<void> cargar() async {
    try {
      _prestamos = await _api.listar();
      error = null;
    } on ApiException catch (e) {
      error = e.mensaje;
    }
    cargando = false;
    notifyListeners();
  }

  Future<void> reintentar() {
    cargando = true;
    notifyListeners();
    return cargar();
  }

  // Después de cada cambio se vuelve a pedir la lista a la API
  Future<void> guardar(Prestamo p) async {
    await (p.id == null ? _api.crear(p) : _api.actualizar(p));
    await cargar();
  }

  Future<void> devolver(Prestamo p) async {
    await _api.devolver(p.id!);
    await cargar();
  }

  Future<void> eliminar(Prestamo p) async {
    await _api.eliminar(p.id!);
    await cargar();
  }
}
