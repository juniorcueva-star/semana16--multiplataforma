import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../models/prestamo.dart';
import '../providers/prestamo_provider.dart';
import '../services/prestamo_api.dart';
import '../tema.dart';

// Se toma del Navigator para que sirva desde una fila o desde una pantalla
OverlayState capaDeAvisos(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).overlay!;

/// Mensaje corto en la parte inferior que desaparece solo.
void mostrarAviso(OverlayState capa, String texto) {
  final aviso = OverlayEntry(
    builder: (_) => Positioned(
      left: 16,
      right: 16,
      bottom: 40,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2E),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: CupertinoColors.white,
            fontSize: 15,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    ),
  );
  capa.insert(aviso);
  Future.delayed(const Duration(seconds: 3), aviso.remove);
}

/// Alerta para los errores que responde la API.
Future<void> mostrarError(BuildContext context, String mensaje) =>
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogo) => CupertinoAlertDialog(
        title: const Text('No se pudo completar'),
        content: Text(mensaje),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );

Future<bool> _confirmar(
  BuildContext context,
  String titulo,
  String detalle,
  String accion, {
  bool destructiva = false,
}) async {
  final respuesta = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogo) => CupertinoAlertDialog(
      title: Text(titulo),
      content: Text(detalle),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(dialogo, false),
          child: const Text('Cancelar'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: destructiva,
          onPressed: () => Navigator.pop(dialogo, true),
          child: Text(accion, semanticsLabel: 'Confirmar $accion'),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Pide confirmación y elimina. Devuelve true si se eliminó.
Future<bool> eliminarPrestamo(BuildContext context, Prestamo p) async {
  final provider = context.read<PrestamoProvider>();
  final capa = capaDeAvisos(context);

  final acepta = await _confirmar(
    context,
    'Eliminar préstamo',
    '${p.equipo} (${p.codigo}) de ${p.estudiante}',
    'Eliminar',
    destructiva: true,
  );
  if (!acepta) return false;

  try {
    await provider.eliminar(p);
    mostrarAviso(capa, 'Préstamo eliminado');
    return true;
  } on ApiException catch (e) {
    if (context.mounted) await mostrarError(context, e.mensaje);
    return false;
  }
}

/// Registra que el equipo volvió al laboratorio.
Future<bool> devolverPrestamo(BuildContext context, Prestamo p) async {
  final provider = context.read<PrestamoProvider>();
  final capa = capaDeAvisos(context);

  final acepta = await _confirmar(
    context,
    'Registrar devolución',
    '¿${p.estudiante} devolvió ${p.codigo}?',
    'Devolver',
  );
  if (!acepta) return false;

  try {
    await provider.devolver(p);
    mostrarAviso(capa, 'Devolución registrada');
    return true;
  } on ApiException catch (e) {
    if (context.mounted) await mostrarError(context, e.mensaje);
    return false;
  }
}

/// Fondo de color que aparece al deslizar una fila.
class FondoDeslizar extends StatelessWidget {
  const FondoDeslizar.devolver({super.key})
    : color = colorVerde,
      icono = CupertinoIcons.arrow_uturn_left,
      alineacion = Alignment.centerLeft;

  const FondoDeslizar.eliminar({super.key})
    : color = colorRojo,
      icono = CupertinoIcons.trash,
      alineacion = Alignment.centerRight;

  final Color color;
  final IconData icono;
  final Alignment alineacion;

  @override
  Widget build(BuildContext context) => Container(
    color: color,
    alignment: alineacion,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Icon(icono, color: CupertinoColors.white),
  );
}
