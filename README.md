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

## Cómo ejecutarlo

1. Clonar el repositorio e instalar dependencias:
   ```bash
   git clone https://github.com/Emireth555/careersync.git
   cd careersync
   flutter pub get
   ```
2. Crear un proyecto en Firebase y activar **Authentication** (correo y
   contraseña) y **Cloud Firestore**.
3. Generar la configuración de Firebase (estos archivos no se versionan):
   ```bash
   flutterfire configure
   ```
4. Publicar las reglas de `firestore.rules` en la consola de Firebase
   (pestaña Reglas).
5. Conectar un dispositivo Android y ejecutar:
   ```bash
   flutter run
   ```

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
- Mensajes de error genéricos que no revelan si un correo existe.
- Verificación de correo obligatoria, exigida también por las reglas de
  Firestore (tablero privado y comunidad).
- Configuración de Firebase excluida del repositorio; copias de seguridad de
  Android y tráfico HTTP desactivados.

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

Joj, Ingeniería en Sistemas Computacionales, ITS Saltillo.