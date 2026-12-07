import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';

import 'providers/prestamo_provider.dart';
import 'screens/lista_screen.dart';
import 'services/prestamo_api.dart';
import 'tema.dart';

void main() => runApp(const PrestamosApp());

class PrestamosApp extends StatelessWidget {
  const PrestamosApp({super.key, this.api});

  final PrestamoApi? api; // las pruebas envían una API simulada

  @override
  Widget build(BuildContext context) {
    // Provider comparte los préstamos con todas las pantallas
    return ChangeNotifierProvider(
      create: (_) => PrestamoProvider(api ?? PrestamoApi())..cargar(),
      child: const CupertinoApp(
        title: 'Préstamos Lab',
        debugShowCheckedModeBanner: false,
        theme: tema,
        // Textos del sistema (calendario, etc.) en español
        localizationsDelegates: GlobalCupertinoLocalizations.delegates,
        supportedLocales: [Locale('es')],
        home: ListaScreen(),
      ),
    );
  }
}
