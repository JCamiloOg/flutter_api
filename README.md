# ISABEL — Aplicación Móvil (`flutter_api`)

Aplicación móvil desarrollada en **Flutter** para la gestión del proyecto formativo **ISABEL**, conectada a una API REST (`api-isabel`).

---

## Arquitectura y Estructura del Proyecto

El proyecto sigue una arquitectura modular por funcionalidades (*feature-first*) dentro de `lib/`:

```text
lib/
├── main.dart                                  # Punto de entrada, tema claro/oscuro y MaterialApp
├── core/
│   ├── config/
│   │   └── env_config.dart                    # Configuración de API_URL vía --dart-define
│   └── network/
│       └── api_client.dart                    # Cliente HTTP centralizado (GET, POST, PUT, PATCH, DELETE)
├── shared/
│   ├── app_theme.dart                         # Paleta de colores (IsabelColors, context.colors) y temas Light/Dark
│   └── main_shell.dart                        # Contenedor principal con BottomNavigationBar (5 secciones)
└── features/
    ├── bills/                                 # Módulo de Gastos (CRUD completo + selector de cajas)
    │   ├── bills_screen.dart
    │   ├── models/bill_model.dart
    │   └── services/bills_services.dart
    ├── clients/
    │   └── client_screen.dart                 # Pantalla de Clientes
    ├── suppliers/
    │   └── suppliers_screen.dart              # Pantalla de Proveedores
    ├── suppliers_category/
    │   └── suppliers_category_screen.dart     # Pantalla de Categorías de Proveedores
    └── users/
        └── users_screen.dart                  # Pantalla de Usuarios
```

---

## Módulos y Funcionalidades

- **Navegación principal (`MainShell`)**: Barra inferior fija (`BottomNavigationBarType.fixed`) con acceso a:
  1. **Facturas / Gastos** (`BillsScreen`)
  2. **Clientes** (`ClientScreen`)
  3. **Proveedores** (`SuppliersScreen`)
  4. **Categorías** (`SuppliersCategoryScreen`)
  5. **Usuarios** (`UsersScreen`)
- **Módulo de Gastos (`features/bills`)**:
  - `GET /expenses`: Listado de gastos con resumen total y *pull-to-refresh*.
  - `GET /expenses/:id`: Vista de detalle en modal inferior (incluye caja registradora y usuario que registró el gasto).
  - `GET /boxes`: Carga de cajas registradoras para el selector desplegable (`DropdownButtonFormField`).
  - `POST /expenses/create`: Registro de nuevos gastos con validación de campos y selector de fecha.
  - `PUT /expenses/:id`: Edición de gastos existentes.
  - `DELETE /expenses/:id`: Eliminación con diálogo de confirmación.
- **Cliente HTTP (`ApiClient`)**: Envuelve `package:http` con cabeceras JSON (`Content-Type`, `Accept`) y soporte opcional para token `Bearer`.
- **Temas (`AppTheme`)**: Soporte automático para modo claro y oscuro (`ThemeMode.system`) usando `google_fonts`.

---

## Requisitos Previos

- **Flutter SDK** (Dart `^3.13.5` según `pubspec.yaml`).
- **Android Studio / VS Code** con emulador Android o dispositivo físico conectado.
- **Backend `api-isabel`** en ejecución (por defecto en `http://localhost:3000/api`).

### Dependencias principales (`pubspec.yaml`)
- `http: ^1.6.0`
- `intl: ^0.20.3`
- `google_fonts: 8.2.1`
- `cupertino_icons: ^1.0.8`

---

## Cómo Ejecutar el Proyecto

1. **Instalar dependencias**:
   ```bash
   flutter pub get
   ```

2. **Verificar dispositivos disponibles**:
   ```bash
   flutter devices
   ```

3. **Ejecutar la aplicación**:

   - **Por defecto** (apunta a `http://localhost:3000/api`, útil en Web/Windows o si usas `adb reverse`):
     ```bash
     flutter run
     ```

   - **En emulador Android** (el `localhost` del PC se accede como `10.0.2.2`):
     ```bash
     flutter run --dart-define=API_URL=http://10.0.2.2:3000/api
     ```

   - **En dispositivo físico** (reemplaza `<IP_LOCAL>` por la IP de tu PC en la red Wi-Fi):
     ```bash
     flutter run --dart-define=API_URL=http://<IP_LOCAL flutter run --dart-define=API_URL=http://localhost:3000/api
     ```

---

## Comandos Útiles

- **Análisis estático de código**:
  ```bash
  flutter analyze
  ```
- **Ejecutar pruebas**:
  ```bash
  flutter test
  ```
- **Compilar APK de lanzamiento (Android)**:
  ```bash
  flutter build apk --release --dart-define=API_URL=https://tu-api.com/api
  ```
