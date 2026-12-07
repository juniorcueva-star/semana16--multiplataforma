# Préstamos Lab — CRUD con API

Control de préstamos de equipos de laboratorio: quién tiene cada equipo, hasta
cuándo y cuáles están vencidos.

**Curso:** Programación Multiplataforma con Flutter
**Integrantes:** Junior Cueva Fabian · Kevin Quispe Ccolque

| Carpeta | Contenido |
| --- | --- |
| `api/` | API REST en Node.js (Express + SQLite) |
| `app/` | Aplicación Flutter para Android e iOS |
| `docs/` | Informe |

## Cómo ejecutar

Se necesita Node.js 22.13 o superior y Flutter.

**1. API** (dejar esta terminal abierta)

```
cd api
npm install
npm start
```

**2. App** en el emulador de Android

```
cd app
flutter pub get
flutter run
```

En un celular físico conectado a la misma red Wi-Fi que la computadora:

```
flutter run --dart-define=API_URL=http://IP_DE_LA_PC:3001
```

## Endpoints

| Método | Ruta | Acción |
| --- | --- | --- |
| GET | `/api/prestamos` | Listar |
| GET | `/api/prestamos/:id` | Ver uno |
| POST | `/api/prestamos` | Crear |
| PUT | `/api/prestamos/:id` | Editar |
| PATCH | `/api/prestamos/:id/devolucion` | Registrar devolución |
| DELETE | `/api/prestamos/:id` | Eliminar |

Reglas: el código tiene el formato `LAP-014`, la fecha límite no puede ser
anterior al préstamo y un equipo no puede estar prestado dos veces a la vez.

## Pruebas

```
cd api
npm test
```

```
cd app
flutter test integration_test
```

Las pruebas de la app se ejecutan dentro del emulador.
