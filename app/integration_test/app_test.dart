import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:prestamos_lab/main.dart';
import 'package:prestamos_lab/models/prestamo.dart';
import 'package:prestamos_lab/services/prestamo_api.dart';

const _json = {
  'id': 1,
  'equipo': 'Router Cisco',
  'codigo': 'ROU-003',
  'estudiante': 'Luis Ramos',
  'fechaPrestamo': '2020-01-01',
  'fechaLimite': '2020-01-05',
  'devuelto': false,
  'fechaDevolucion': null,
};

// API simulada: las pruebas no necesitan el servidor encendido
PrestamoApi _api(http.Response Function() responder) => PrestamoApi(
  cliente: MockClient((_) async => responder()),
  baseUrl: 'http://prueba',
);

http.Response _respuesta(Object cuerpo, [int estado = 200]) => http.Response(
  jsonEncode(cuerpo),
  estado,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

// Se ejecutan dentro del emulador: flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('El estado se calcula según la fecha límite', () {
    final p = Prestamo.fromJson(_json);

    expect(p.estado(DateTime(2020, 1, 5)), EstadoPrestamo.prestado);
    expect(p.estado(DateTime(2020, 1, 6)), EstadoPrestamo.vencido);
    expect(p.diasDeAtraso(DateTime(2020, 1, 8)), 3);
  });

  test('El préstamo se envía con fechas en formato ISO', () {
    expect(Prestamo.fromJson(_json).toJson()['fechaLimite'], '2020-01-05');
  });

  test('listar convierte el JSON en objetos', () async {
    final lista = await _api(() => _respuesta([_json])).listar();

    expect(lista.single.codigo, 'ROU-003');
  });

  test('El mensaje de error de la API llega a la app', () {
    final api = _api(
      () => _respuesta({'mensaje': 'El equipo ya está prestado'}, 409),
    );

    expect(
      api.crear(Prestamo.fromJson(_json)),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          'El equipo ya está prestado',
        ),
      ),
    );
  });

  testWidgets('La lista muestra los préstamos de la API', (tester) async {
    await tester.pumpWidget(PrestamosApp(api: _api(() => _respuesta([_json]))));
    await tester.pumpAndSettle();

    expect(find.text('Router Cisco'), findsOneWidget);
    expect(find.text('Vencidos'), findsOneWidget);
  });

  testWidgets('Deslizar una fila pide confirmación', (tester) async {
    await tester.pumpWidget(PrestamosApp(api: _api(() => _respuesta([_json]))));
    await tester.pumpAndSettle();

    // Hacia la derecha: devolver
    await tester.drag(find.text('Router Cisco'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Registrar devolución'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    // Hacia la izquierda: eliminar
    await tester.drag(find.text('Router Cisco'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar préstamo'), findsOneWidget);
  });

  testWidgets('Sin conexión se ofrece reintentar', (tester) async {
    final api = _api(() => throw http.ClientException('sin red'));

    await tester.pumpWidget(PrestamosApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo conectar con la API'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
