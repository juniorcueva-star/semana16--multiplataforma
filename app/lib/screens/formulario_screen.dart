import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../models/prestamo.dart';
import '../providers/prestamo_provider.dart';
import '../services/prestamo_api.dart';
import '../tema.dart';
import '../widgets/acciones.dart';

/// Formulario para registrar o editar un préstamo.
class FormularioScreen extends StatefulWidget {
  const FormularioScreen({super.key, this.prestamo});

  final Prestamo? prestamo;

  // Sin argumento registra uno nuevo; con argumento edita el existente
  static void abrir(BuildContext context, [Prestamo? prestamo]) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => FormularioScreen(prestamo: prestamo),
      ),
    );
  }

  @override
  State<FormularioScreen> createState() => _FormularioScreenState();
}

class _FormularioScreenState extends State<FormularioScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _equipo = TextEditingController(text: widget.prestamo?.equipo);
  late final _codigo = TextEditingController(text: widget.prestamo?.codigo);
  late final _estudiante = TextEditingController(
    text: widget.prestamo?.estudiante,
  );
  late DateTime _fechaPrestamo = widget.prestamo?.fechaPrestamo ?? Fechas.hoy();
  late DateTime _fechaLimite = widget.prestamo?.fechaLimite ?? Fechas.enDias(3);
  bool _guardando = false;

  @override
  void dispose() {
    _equipo.dispose();
    _codigo.dispose();
    _estudiante.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;
    if (_fechaLimite.isBefore(_fechaPrestamo)) {
      await mostrarError(context, 'La fecha límite es anterior al préstamo');
      return;
    }

    final esNuevo = widget.prestamo == null;
    final navegador = Navigator.of(context);
    final capa = Overlay.of(context, rootOverlay: true);
    setState(() => _guardando = true);

    try {
      await context.read<PrestamoProvider>().guardar(
        Prestamo(
          id: widget.prestamo?.id,
          equipo: _equipo.text.trim(),
          codigo: _codigo.text.trim().toUpperCase(),
          estudiante: _estudiante.text.trim(),
          fechaPrestamo: _fechaPrestamo,
          fechaLimite: _fechaLimite,
        ),
      );
      navegador.pop();
      mostrarAviso(capa, esNuevo ? 'Préstamo registrado' : 'Cambios guardados');
    } on ApiException catch (e) {
      // Ejemplo: la API rechaza un equipo que ya está prestado
      if (!mounted) return;
      setState(() => _guardando = false);
      await mostrarError(context, e.mensaje);
    }
  }

  // Selector de fecha estilo iOS en la parte inferior
  Future<void> _elegirFecha(
    DateTime actual,
    ValueChanged<DateTime> alCambiar,
  ) async {
    FocusScope.of(context).unfocus();
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (hoja) => Container(
        height: 320,
        color: colorTarjeta,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.pop(hoja),
                  child: const Text('Listo'),
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: actual,
                  onDateTimeChanged: (f) => setState(() => alCambiar(f)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prestamo = widget.prestamo;
    final esNuevo = prestamo == null;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Préstamos',
        middle: Text(esNuevo ? 'Nuevo' : 'Editar'),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              CupertinoFormSection.insetGrouped(
                header: const Text('EQUIPO'),
                children: [
                  _campo('Nombre', 'Laptop, router...', _equipo, (v) {
                    return v!.trim().isEmpty ? 'Ingrese el equipo' : null;
                  }),
                  _campo('Código', 'LAP-014', _codigo, (v) {
                    final formato = RegExp(r'^[A-Za-z]{3}-\d{3}$');
                    return formato.hasMatch(v!.trim())
                        ? null
                        : 'Use el formato LAP-014';
                  }),
                ],
              ),
              CupertinoFormSection.insetGrouped(
                header: const Text('RESPONSABLE'),
                children: [
                  _campo('Alumno', 'Nombre y apellido', _estudiante, (v) {
                    return v!.trim().isEmpty ? 'Ingrese el estudiante' : null;
                  }),
                ],
              ),
              CupertinoFormSection.insetGrouped(
                header: const Text('FECHAS'),
                children: [
                  _fecha('Préstamo', _fechaPrestamo, (f) => _fechaPrestamo = f),
                  _fecha('Devolver hasta', _fechaLimite, (f) {
                    _fechaLimite = f;
                  }),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: CupertinoButton.filled(
                  onPressed: _guardando ? null : _guardar,
                  child: Text(
                    esNuevo ? 'Registrar préstamo' : 'Guardar cambios',
                    style: const TextStyle(color: CupertinoColors.white),
                  ),
                ),
              ),
              if (!esNuevo && !prestamo.devuelto)
                _boton('Marcar como devuelto', colorVerde, () async {
                  final navegador = Navigator.of(context);
                  if (await devolverPrestamo(context, prestamo)) {
                    navegador.pop();
                  }
                }),
              if (!esNuevo)
                _boton('Eliminar préstamo', colorRojo, () async {
                  final navegador = Navigator.of(context);
                  if (await eliminarPrestamo(context, prestamo)) {
                    navegador.pop();
                  }
                }),
            ],
          ),
        ),
      ),
    );
  }

  // Fila de texto reutilizable (función con argumentos)
  Widget _campo(
    String etiqueta,
    String ayuda,
    TextEditingController controlador,
    FormFieldValidator<String> validar,
  ) => CupertinoTextFormFieldRow(
    controller: controlador,
    prefix: SizedBox(width: 70, child: Text(etiqueta)),
    placeholder: ayuda,
    textCapitalization: etiqueta == 'Código'
        ? TextCapitalization.characters
        : TextCapitalization.words,
    validator: validar,
  );

  Widget _fecha(
    String etiqueta,
    DateTime valor,
    ValueChanged<DateTime> alCambiar,
  ) => CupertinoListTile(
    title: Text(etiqueta),
    additionalInfo: Text(fechaCorta(valor)),
    trailing: const CupertinoListTileChevron(),
    onTap: () => _elegirFecha(valor, alCambiar),
  );

  Widget _boton(String texto, Color color, VoidCallback alPresionar) =>
      CupertinoButton(
        onPressed: alPresionar,
        child: Text(texto, style: TextStyle(color: color)),
      );
}

/// Fechas sin hora, para comparar solo días.
abstract final class Fechas {
  static DateTime hoy() => enDias(0);

  static DateTime enDias(int dias) {
    final ahora = DateTime.now();
    return DateTime(ahora.year, ahora.month, ahora.day + dias);
  }
}
