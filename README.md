# App Iglesia — Etapa 1: Estructura base

Esta es la base del proyecto: pubspec, carpetas, Riverpod, GoRouter, tema
Material 3, sistema responsive y ajustes para dispositivos de bajos
recursos. **Todavia no incluye** la logica de Firestore, deteccion del
Live, reproductor de YouTube ni notificaciones FCM — eso es la Etapa 2.

## Estructura de carpetas

```
lib/
├── core/
│   ├── router/          # GoRouter + nombres de rutas centralizados
│   ├── theme/            # Tema Material 3 (ColorScheme.fromSeed)
│   ├── constants/        # Constantes globales (nombre de iglesia, colecciones Firestore, etc.)
│   ├── responsive/       # Breakpoints y helpers responsive (ResponsiveBuilder, responsiveValue)
│   └── services/         # (vacio por ahora) Aqui iran FirestoreService, FcmService en la Etapa 2
│
├── features/
│   ├── home/presentation/       # Pantalla de inicio
│   ├── live/presentation/       # Pantalla del live (placeholder por ahora)
│   ├── social/                  # Pantalla + modelo de redes sociales
│   └── notifications/           # (vacio por ahora) Logica de FCM en la Etapa 2
│
└── main.dart
```

## Como correrlo

```bash
flutter pub get
flutter run
```

## Configurar Firebase (pendiente de hacer con tu proyecto real)

1. Crear el proyecto en Firebase Console (o usar uno existente).
2. Instalar FlutterFire CLI: `dart pub global activate flutterfire_cli`.
3. Ejecutar `flutterfire configure` dentro de este proyecto. Esto genera
   `lib/firebase_options.dart` automaticamente.
4. En `lib/main.dart`, descomentar:
   ```dart
   import 'package:firebase_core/firebase_core.dart';
   import 'firebase_options.dart';
   // ...
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
5. Agregar `firebase_core` ya esta en `pubspec.yaml`; correr `flutter pub get`.

No se incluyen los archivos `google-services.json` / `GoogleService-Info.plist`
ni carpetas nativas completas de Android/iOS porque dependen del proyecto
real de Firebase — se generan con `flutterfire configure`.

## Ajustar datos reales

Editar `lib/core/constants/app_constants.dart`:
- Nombre y descripcion de la iglesia.
- URLs reales de redes sociales.
- Color semilla del tema en `lib/core/theme/app_theme.dart`.

## Sistema responsive

`lib/core/responsive/breakpoints.dart` define:
- `ScreenSize` (`smallPhone`, `largePhone`, `tablet`), segun el **ancho
  disponible** (no el dispositivo fisico) — funciona bien tambien en
  horizontal.
- `ResponsiveBuilder`: widget para elegir un layout distinto segun el
  tamano.
- `responsiveValue<T>()`: helper para valores simples (padding, tamano de
  icono, etc.) que cambian segun pantalla, sin tener que escribir
  condicionales en cada widget.

Las pantallas de Inicio y Redes sociales ya usan este sistema como
ejemplo (columna centrada con ancho maximo en tablet; grilla en vez de
lista en Redes sociales).

## Rendimiento en dispositivos antiguos

En `main.dart`, `_configureForLowEndDevices()` limita el tamano del cache
de imagenes. Ademas:
- Transiciones de pagina simples (fade, 180ms) en `app_router.dart`.
- Sin sombras/gradientes pesados en el tema.
- `cached_network_image` ya esta en `pubspec.yaml` para cuando se agreguen
  los thumbnails del Live (evita recargar imagenes repetidamente).

## Diagnostico del error 152-4 al reproducir el Live (resuelto con cambio de paquete)

Sintoma: al reproducir el video de prueba, el player mostraba "error 152-4"
("This video is unavailable").

Se investigaron dos causas distintas en el camino:
1. Un crash real en `webview_flutter_android` (`Null check operator used on
   a null value`) que se resolvio temporalmente con un
   `dependency_overrides`. Ese override ya **no esta** en el proyecto,
   porque dejo de ser necesario al cambiar de paquete (ver punto 2).
2. La causa de fondo del 152-4 en si: es un problema conocido y sin
   solucion universal documentada en reproductores de YouTube embebidos
   via WebView en Android — ocurre en varias librerias distintas, no solo
   en la nuestra. La causa mas probable: el paquete anterior
   (`youtube_player_iframe`) cargaba YouTube desde una pagina HTML local
   dentro del WebView, sin un origen/referrer `https://` valido, y YouTube
   rechaza esas conexiones.

**Decision:** se reemplazo `youtube_player_iframe` (basado en
`webview_flutter`) por `youtube_player_flutter` (basado en
`flutter_inappwebview`, un motor de WebView distinto), que tiene mucho
mas uso en produccion y mejor historial resolviendo este tipo de
problema. Ver seccion "Etapa 2 — Paso 2" abajo para los detalles del
paquete actual.

## Etapa 2 — Paso 1: Firestore (ya implementado)

Archivos nuevos:
- `lib/features/live/domain/live_info.dart` — modelo `LiveInfo`.
- `lib/features/live/domain/live_state.dart` — estados `LiveLoading` /
  `LiveActive` / `LiveInactive` / `LiveError` (sealed class).
- `lib/features/live/data/live_repository.dart` — lee `live/current` en
  Firestore en tiempo real (`snapshots()`).
- `lib/features/live/application/live_providers.dart` — providers de
  Riverpod: `liveInfoStreamProvider` (crudo) y `liveStateProvider`
  (ya interpretado, listo para la UI).

### Como probarlo con un documento de prueba

1. En Firebase Console → Firestore Database, crear la coleccion `live`
   con el documento `current` y estos campos:
   ```
   videoId: "dQw4w9WgXcQ"        (string)
   liveUrl: "https://www.youtube.com/watch?v=dQw4w9WgXcQ"  (string)
   title: "Culto de prueba"       (string)
   thumbnail: "https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg" (string)
   isLive: true                    (boolean)
   startedAt: <timestamp actual>
   updatedAt: <timestamp actual>
   ```
2. Completar primero la configuracion de Firebase (seccion de arriba,
   `flutterfire configure`) y descomentar `Firebase.initializeApp` en
   `main.dart`.
3. En cualquier widget (por ahora no hay UI conectada todavia, ese es el
   Paso 2), se puede probar el provider asi:
   ```dart
   final state = ref.watch(liveStateProvider);
   ```
4. Cambiando `isLive` a `false` o borrando el documento, `liveStateProvider`
   debe pasar a `LiveInactive` automaticamente (es un stream en tiempo real).

Todavia **no** conecte esto a `LiveScreen` — eso es el Paso 2, para probar
Firestore de forma aislada primero.

## Etapa 2 — Paso 2: Pantalla del Live conectada (ya implementado)

Archivos nuevos/modificados:
- `lib/features/live/presentation/widgets/live_player.dart` — reproductor
  embebido con **`youtube_player_flutter`** (usa `flutter_inappwebview`
  por debajo, no `webview_flutter`). Sin pantalla completa todavia — eso
  es el Paso 3.
- `lib/features/live/presentation/live_screen.dart` — reescrita.
  Consume `liveStateProvider` y hace `switch` exhaustivo sobre los 4
  estados (`LiveLoading`, `LiveActive`, `LiveInactive`, `LiveError`).
  En tablet, video + detalles se muestran lado a lado (`Row`); en
  telefono, apilados (`Column` con scroll).

Dependencia actual en `pubspec.yaml`: `youtube_player_flutter` (reemplazo
`youtube_player_iframe`, ver seccion de diagnostico arriba).

### Configuracion de Android requerida por youtube_player_flutter

En `android/app/build.gradle` (el que generaste tu, no viene de mi lado):
```gradle
android {
    defaultConfig {
        minSdkVersion 17   // o mayor, si ya lo tienes en un valor mas alto
    }
}
```
El proyecto ya debe soportar AndroidX (los templates modernos de
`flutter create` lo hacen por defecto).

### Antes de probar

1. Verificar el `minSdkVersion` como arriba.
2. Verificar que `android/app/src/main/AndroidManifest.xml` tenga el
   permiso de Internet:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
3. `flutter clean && flutter pub get && flutter run`.
4. Con el documento de prueba de Firestore en `isLive: true`, la pantalla
   `/live` deberia mostrar el reproductor con ese `videoId`.
5. Cambiar `isLive` a `false` deberia volver al mensaje "no hay
   transmision en vivo" automaticamente, sin recargar la app.

Todavia **no** hay boton de pantalla completa ni soporte de orientacion
horizontal en el reproductor — eso es el Paso 3.

## Proxima etapa (no incluida todavia)

- `core/services/firestore_service.dart` y `fcm_service.dart` para FCM.
- Reproductor de YouTube con modo pantalla completa + soporte horizontal
  en `LiveScreen` (`YoutubePlayerBuilder` de `youtube_player_flutter`).
- Manejo de notificaciones FCM en foreground/background/terminated y
  apertura directa de `/live` al tocar la notificacion.
