import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../models/prestamo.dart';
import '../screens/formulario_screen.dart';
import '../tema.dart';
import 'acciones.dart';

/// Tarjeta de un préstamo. Se desliza para devolver o eliminar.
class FilaPrestamo extends StatelessWidget {
  const FilaPrestamo(this.prestamo, {super.key});

  final Prestamo prestamo;

  String _detalle(DateTime hoy) {
    if (prestamo.devuelto) {
      return 'Devuelto el ${fechaCorta(prestamo.fechaDevolucion!)}';
    }
    final atraso = prestamo.diasDeAtraso(hoy);
    if (atraso > 0) {
      return atraso == 1 ? 'Venció hace 1 día' : 'Venció hace $atraso días';
    }
    return 'Vence el ${fechaCorta(prestamo.fechaLimite)}';
  }

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    final estado = prestamo.estado(hoy);
    // Contexto de la pantalla: sigue existiendo aunque la fila desaparezca
    final pantalla = Navigator.of(context).context;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Dismissible(
          key: ValueKey(prestamo.id),
          direction: prestamo.devuelto
              ? DismissDirection.endToStart
              : DismissDirection.horizontal,
          background: const FondoDeslizar.devolver(),
          secondaryBackground: const FondoDeslizar.eliminar(),
          // La fila regresa a su sitio y la API decide si se quita
          confirmDismiss: (direccion) async {
            unawaited(
              direccion == DismissDirection.startToEnd
                  ? devolverPrestamo(pantalla, prestamo)
                  : eliminarPrestamo(pantalla, prestamo),
            );
            return false;
          },
          child: ColoredBox(
            color: colorTarjeta,
            child: CupertinoListTile(
              padding: const EdgeInsets.all(14),
              leadingSize: 42,
              leading: Container(
                decoration: BoxDecoration(
                  color: estado.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(estado.icono, color: estado.color, size: 22),
              ),
              title: Text(prestamo.equipo),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${prestamo.codigo} · ${prestamo.estudiante}'),
                  Text(_detalle(hoy), style: TextStyle(color: estado.color)),
                ],
              ),
              trailing: const CupertinoListTileChevron(),
              onTap: () => FormularioScreen.abrir(context, prestamo),
            ),
          ),
        ),
      ),
    );
  }
}
