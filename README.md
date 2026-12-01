# CareerSync

Aplicación móvil (Flutter + Firebase) para estudiantes y perfiles junior que buscan
prácticas o su primer empleo. Centraliza el seguimiento de postulaciones en un
tablero en tiempo real y ofrece una bolsa de vacantes compartida por la comunidad.

## Funcionalidades

- **Autenticación:** registro e inicio de sesión con correo y contraseña,
  verificación de correo obligatoria y recuperación de contraseña.
- **Tablero privado:** CRUD de postulaciones por etapa (Aplicado, Entrevista RH,
  Prueba técnica, Oferta, Rechazado), con modalidad, rango salarial, fechas y notas.
- **Métricas:** total, activas, tasa de respuesta, distribución por etapa y
  próximas fechas, calculadas al instante.
- **Comunidad:** feed en tiempo real de vacantes compartidas; guardar (con
  filtro "Guardadas"), reportar e importar una vacante al tablero personal.

## Tecnologías

Flutter · Dart · Firebase Authentication · Cloud Firestore · Riverpod ·
url_launcher

## Estructura

```
lib/
├── core/          tema, validadores, formateadores, widgets compartidos
├── models/        JobApplication, SharedJob, enums
├── services/      AuthService, ApplicationsService, JobsService
├── providers/     providers de Riverpod (sesión y datos)
└── features/      auth, board, metrics, community, home
firestore.rules    reglas de seguridad de Firestore
```

## Requisitos previos

- Flutter estable con Dart 3.13.2 o superior (probado con Flutter 3.47.2).
- Android Studio o el SDK de Android, y un teléfono Android con depuración USB
  (o un emulador con Google Play).
- [Firebase CLI](https://firebase.google.com/docs/cli) con sesión iniciada
  (`firebase login`).
- FlutterFire CLI:
  ```bash
  dart pub global activate flutterfire_cli
  ```

## Cómo ejecutarlo

1. Clonar el repositorio e instalar dependencias:
   ```bash
   git clone https://github.com/Emireth555/careersync.git
   cd careersync
   flutter pub get
   ```
2. Crear un proyecto en Firebase y activar **Authentication** (proveedor
   correo y contraseña) y **Cloud Firestore**.
   Recomendado en *Authentication → Configuración*: activar la **protección
   contra enumeración de correos** y una **política de contraseñas** igual a la
   de la app (8 caracteres con mayúscula, minúscula, número y símbolo).
3. Generar la configuración de Firebase para **tu** proyecto:
   ```bash
   flutterfire configure
   ```
   Esto crea `lib/firebase_options.dart` y `android/app/google-services.json`,
   que no se versionan. El `firebase.json` del repositorio apunta al proyecto
   original del autor; `flutterfire configure` lo reemplaza por el tuyo.
4. Publicar las reglas: copiar el contenido de `firestore.rules` en la consola
   de Firebase (*Firestore Database → Reglas*) y pulsar **Publicar**.
5. Conectar un dispositivo Android y ejecutar:
   ```bash
   flutter run
   ```

### Compilar un APK de release

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`. Para este
proyecto académico se firma con la llave de depuración.

## Pruebas

```bash
flutter analyze
flutter test
```

## Seguridad (OWASP Mobile Top 10)

- Validación de entradas en el cliente y en las reglas de Firestore (tipos,
  longitudes, enlaces `https`).
- Datos privados aislados por usuario mediante reglas de acceso.
- Contadores de la comunidad protegidos en ambos sentidos: el contador solo
  cambia en ±1 si se crea o borra el propio marcador, y el marcador solo puede
  crearse o borrarse si el contador cambia en esa misma operación.
- Las postulaciones importadas de la Comunidad conservan puesto, empresa y
  modalidad: la app los muestra de solo lectura y las reglas rechazan cambiarlos.
- Mensajes de error genéricos que no revelan si un correo existe.
- Verificación de correo obligatoria, exigida también por las reglas de
  Firestore (tablero privado y comunidad).
- Configuración de Firebase excluida del repositorio; copias de seguridad de
  Android y tráfico HTTP desactivados.
- Código ofuscado en el APK de release (`--obfuscate`).

**Limitaciones conocidas:** las vacantes con 3 o más reportes se ocultan en
la app (moderación del lado del cliente); las reglas no impiden leerlas
directamente por la API. La caché local de Firestore permanece en el
almacenamiento privado de la app después de cerrar sesión.

## Proceso de desarrollo

Proyecto desarrollado con asistencia de IA siguiendo un plan por fases, con
prompts acotados, ramas por fase en Git y revisión de apego a OWASP:

1. Arquitectura base
2. Autenticación
3. Servicios de datos
4. Tablero privado
5. Métricas
6. Comunidad
7. Pulido y revisión de seguridad

## Autor

Johana Emireth Cerda Flores, Ingeniería en Sistemas Computacionales, ITS Saltillo.
