/// Dirección de la API. En el emulador de Android, 10.0.2.2 es la computadora.
/// Para un celular físico:
/// flutter run --dart-define=API_URL=http://IP_DE_LA_PC:3001
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:3001',
);
