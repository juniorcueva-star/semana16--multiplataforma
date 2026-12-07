import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/prestamo.dart';

/// Error con un mensaje listo para mostrar al usuario.
class ApiException implements Exception {
  const ApiException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Todas las peticiones HTTP de la aplicación.
class PrestamoApi {
  PrestamoApi({http.Client? cliente, this.baseUrl = apiUrl})
    : _cliente = cliente ?? http.Client();

  final http.Client _cliente;
  final String baseUrl;

  // READ
  Future<List<Prestamo>> listar() async {
    final datos = await _enviar('GET') as List<dynamic>;
    return datos
        .map((item) => Prestamo.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // CREATE
  Future<void> crear(Prestamo p) => _enviar('POST', cuerpo: p.toJson());

  // UPDATE
  Future<void> actualizar(Prestamo p) =>
      _enviar('PUT', ruta: '/${p.id}', cuerpo: p.toJson());

  Future<void> devolver(int id) => _enviar('PATCH', ruta: '/$id/devolucion');

  // DELETE
  Future<void> eliminar(int id) => _enviar('DELETE', ruta: '/$id');

  Future<dynamic> _enviar(
    String metodo, {
    String ruta = '',
    Map<String, dynamic>? cuerpo,
  }) async {
    final peticion = http.Request(
      metodo,
      Uri.parse('$baseUrl/api/prestamos$ruta'),
    );
    if (cuerpo != null) {
      peticion.headers['content-type'] = 'application/json';
      peticion.body = jsonEncode(cuerpo);
    }

    final http.Response respuesta;
    try {
      // Si el servidor no contesta en 8 segundos se cancela la espera
      respuesta = await _cliente
          .send(peticion)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
    } on TimeoutException {
      throw const ApiException('La API tardó demasiado en responder');
    } on http.ClientException {
      throw const ApiException('No se pudo conectar con la API');
    }

    final datos = respuesta.body.isEmpty ? null : jsonDecode(respuesta.body);
    if (respuesta.statusCode >= 400) {
      // La API explica el motivo en el campo "mensaje"
      throw ApiException(
        (datos as Map<String, dynamic>?)?['mensaje'] as String? ??
            'Error ${respuesta.statusCode}',
      );
    }
    return datos;
  }
}
