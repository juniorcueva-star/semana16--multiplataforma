import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import '../models/prestamo.dart';
import '../providers/prestamo_provider.dart';
import '../tema.dart';
import '../widgets/fila_prestamo.dart';
import 'formulario_screen.dart';

/// Pantalla principal: resumen, buscador y lista de préstamos.
class ListaScreen extends StatelessWidget {
  const ListaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PrestamoProvider>();

    return CupertinoPageScaffold(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Préstamos'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => FormularioScreen.abrir(context),
              child: const Icon(
                CupertinoIcons.add,
                semanticLabel: 'Nuevo préstamo',
              ),
            ),
          ),
          // Deslizar hacia abajo vuelve a consultar la API
          CupertinoSliverRefreshControl(onRefresh: provider.cargar),
          ..._contenido(context, provider),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  List<Widget> _contenido(BuildContext context, PrestamoProvider provider) {
    if (provider.cargando) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ];
    }
    if (provider.error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Mensaje(
            icono: CupertinoIcons.wifi_slash,
            texto: provider.error!,
            boton: 'Reintentar',
            alPresionar: provider.reintentar,
          ),
        ),
      ];
    }

    final visibles = provider.visibles;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            spacing: 10,
            children: [
              for (final estado in EstadoPrestamo.values)
                Expanded(child: _Resumen(estado, provider)),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: CupertinoSearchTextField(
            placeholder: 'Equipo, código o estudiante',
            onChanged: provider.buscar,
          ),
        ),
      ),
      if (visibles.isEmpty)
        SliverToBoxAdapter(
          child: _Mensaje(
            icono: CupertinoIcons.tray,
            texto: provider.sinDatos
                ? 'Todavía no hay préstamos'
                : 'No hay resultados',
          ),
        )
      else
        SliverList.builder(
          itemCount: visibles.length,
          itemBuilder: (_, i) => FilaPrestamo(visibles[i]),
        ),
    ];
  }
}

/// Tarjeta con la cantidad por estado; al tocarla filtra la lista.
class _Resumen extends StatelessWidget {
  const _Resumen(this.estado, this.provider);

  final EstadoPrestamo estado;
  final PrestamoProvider provider;

  @override
  Widget build(BuildContext context) {
    final activa = provider.filtro == estado;

    return GestureDetector(
      onTap: () => provider.filtrar(estado),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: activa ? estado.color.withValues(alpha: 0.2) : colorTarjeta,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: activa ? estado.color : colorTarjeta,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              '${provider.contar(estado)}',
              style: TextStyle(
                color: estado.color,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              estado.plural,
              style: const TextStyle(color: colorTextoGris, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({
    required this.icono,
    required this.texto,
    this.boton,
    this.alPresionar,
  });

  final IconData icono;
  final String texto;
  final String? boton;
  final VoidCallback? alPresionar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, size: 60, color: colorTextoGris),
          const SizedBox(height: 12),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(color: colorTextoGris),
          ),
          if (boton != null)
            CupertinoButton(onPressed: alPresionar, child: Text(boton!)),
        ],
      ),
    );
  }
}
