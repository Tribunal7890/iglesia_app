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

## Etapa 2 — Paso 3: Pantalla completa + orientacion horizontal (ya implementado)

`lib/features/live/presentation/live_screen.dart` se reestructuro:
- Se elimino el widget separado `live_player.dart`: `YoutubePlayerBuilder`
  necesita recibir un `YoutubePlayer` directamente (con acceso a su
  `controller`), asi que la creacion del controller ahora vive en
  `_LiveActiveScreenState`.
- `_LiveActiveScreen` envuelve **todo su Scaffold** (AppBar incluido) en
  `YoutubePlayerBuilder`. Este es el patron recomendado por el paquete:
  cuando el usuario toca el boton de pantalla completa del reproductor,
  el paquete reemplaza el arbol por una ruta especial a pantalla
  completa (ocultando el AppBar y todo lo demas), bloquea la orientacion
  a horizontal, y al salir (boton de salir o back) restaura todo
  automaticamente — normal / fullscreen, portrait / landscape, SafeArea
  y controles accesibles, todo manejado por el paquete sin codigo manual
  adicional de nuestra parte.

### Importante: revisar tu `android/` local

No se debe restringir la orientacion de forma fija. Si en
`android/app/src/main/AndroidManifest.xml` la actividad principal tiene:
```xml
<activity android:screenOrientation="portrait" ...>
```
hay que quitar ese atributo (o cambiarlo a `unspecified`/`fullSensor`),
porque si esta fijo en portrait, la pantalla completa nunca podra rotar
a horizontal sin importar lo que haga el paquete. `main.dart` de este
proyecto no restringe la orientacion por codigo, asi que si algo la esta
bloqueando, es este atributo del manifiesto (que viene de tu `android/`
local, no del mio).

### Como probarlo

1. Con el Live activo, entrar a `/live`.
2. Tocar el icono de pantalla completa en los controles del reproductor.
3. Deberia rotar a horizontal y ocupar toda la pantalla, ocultando el
   AppBar.
4. Salir de pantalla completa (boton de salir o back) deberia volver al
   modo normal integrado, con el AppBar y los detalles del Live de
   vuelta.

## Etapa 2 — Paso 4: FCM (ya implementado)

Archivo nuevo: `lib/features/notifications/fcm_service.dart` — clase
`FcmService`:
- Pide permiso de notificaciones (`requestPermission()`, cubre iOS y
  Android 13+).
- Se suscribe al topic `AppConstants.fcmTopicLive` (asi la Cloud Function
  solo necesita enviar el mensaje a ese topic, no a cada dispositivo
  individualmente).
- **App abierta (foreground):** por ahora solo deja un log; la UI ya se
  actualiza sola porque `/` y `/live` escuchan Firestore en tiempo real.
  Si mas adelante se quiere un aviso visual tipo banner con la app
  abierta, este es el lugar para agregar un paquete de notificaciones
  locales — no se agrego ahora para no sumar una dependencia que no pediste.
- **App en segundo plano**, usuario toca la notificacion:
  `FirebaseMessaging.onMessageOpenedApp` navega a `/live`.
- **App cerrada**, usuario abre la app tocando la notificacion:
  `getInitialMessage()` al arrancar navega a `/live`.
- Tambien se agrego `firebaseMessagingBackgroundHandler`, una funcion de
  nivel superior requerida por Firebase para procesar mensajes cuando la
  app esta en background/cerrada (se ejecuta en un isolate separado).

`main.dart` ahora crea un `ProviderContainer` explicito (con
`UncontrolledProviderScope`) en vez de dejar que `ProviderScope` lo cree
solo, porque `FcmService` necesita leer el router (`appRouterProvider`)
para poder navegar a `/live` antes de que exista un arbol de widgets
(por ejemplo, al abrir la app tocando una notificacion con la app
cerrada).

### Para activarlo

Todo el bloque de Firebase + FCM en `main.dart` esta comentado hasta
completar `flutterfire configure` (igual que Firestore). Cuando lo
completes, descomentar junto:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'features/notifications/fcm_service.dart';
import 'firebase_options.dart';
// ...
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
// ...
await FcmService(container).initialize();
```

### Android: permiso de notificaciones (API 33+)

En `android/app/src/main/AndroidManifest.xml` (tu archivo local):
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```
No hace falta declarar ningun servicio de Firebase Messaging a mano: el
plugin `firebase_messaging` ya registra el suyo automaticamente al
correr `flutter pub get` (mediante fusion de manifiestos).

### Probarlo (una vez conectado Firebase)

Desde Firebase Console → Cloud Messaging → nueva notificacion de prueba,
enviarla al topic `live_notifications` (o a un token de dispositivo
especifico para pruebas). Probar los 3 casos: con la app abierta, con la
app en segundo plano, y con la app completamente cerrada — en los dos
ultimos, tocar la notificacion deberia abrir la app directo en `/live`.

## Cloud Functions: YouTube Data API -> Firestore -> FCM (ya implementado)

Carpeta nueva `functions/` (proyecto Node.js/TypeScript separado del
codigo Flutter, como es estandar en Firebase):

```
functions/
├── package.json
├── tsconfig.json
├── .env.example        # copiar a .env y completar YOUTUBE_CHANNEL_ID
└── src/
    ├── index.ts         # el scheduler (Cloud Function programada)
    ├── liveSync.ts       # logica: comparar YouTube vs Firestore y actuar
    ├── youtube.ts         # llamada a la YouTube Data API (search.list)
    └── config.ts          # nombres de coleccion/doc/topic (deben coincidir con Flutter)
```

Tambien en la raiz del proyecto: `firebase.json` (apunta a `functions/` y
a las reglas de Firestore), `firestore.rules` (el documento `live/current`
es de lectura publica; solo las Cloud Functions pueden escribirlo) y
`firestore.indexes.json` (vacio, no hacen falta indices compuestos).

### Como funciona

Una Cloud Function programada (`checkYoutubeLive`) corre cada 15 minutos:
1. Consulta la YouTube Data API (`search.list` con `eventType=live`) para
   saber si el canal tiene una transmision activa ahora mismo.
2. Compara el resultado con lo que ya hay en `live/current` en Firestore.
3. Si hay un live **nuevo** (no habia antes, o cambio el videoId):
   actualiza Firestore y envia la notificacion FCM al topic
   `live_notifications`.
4. Si sigue el mismo live: solo actualiza `updatedAt` (no vuelve a
   notificar).
5. Si el live que estaba activo ya termino: marca `isLive: false`.
6. Si no hay live y tampoco lo habia antes: no toca Firestore (evita
   escrituras innecesarias).

### Por que cada 15 minutos (y no mas seguido)

`search.list` es el unico endpoint de la YouTube Data API que permite
preguntar "¿este canal esta en vivo?" sin conocer el videoId de
antemano, y cuesta **100 unidades de cuota por llamada**. La cuota
gratuita diaria es de 10,000 unidades → maximo 100 llamadas/dia. Cada 15
minutos son 96 llamadas/dia, dejando algo de margen.

Si se necesita deteccion mas rapida:
- Pedir un aumento de cuota en Google Cloud Console → APIs & Services →
  YouTube Data API v3 → Quotas, o
- Restringir el `schedule` en `functions/src/index.ts` a las horas en
  las que la iglesia suele transmitir (por ejemplo, solo domingos de
  8am a 1pm), para poder revisar cada 2-3 minutos solo en esas horas sin
  pasarse de cuota el resto de la semana. No se implemento esto todavia
  para no sobre-complicar antes de ver como funciona el schedule simple.

### Configuracion antes de desplegar

1. **Habilitar la YouTube Data API v3** en el proyecto de Google Cloud
   asociado a tu proyecto de Firebase (Google Cloud Console → APIs &
   Services → Library → buscar "YouTube Data API v3" → Enable).
2. **Crear una API key** (Google Cloud Console → APIs & Services →
   Credentials → Create Credentials → API key). Restringirla a la
   YouTube Data API v3 por seguridad.
3. Guardarla como secret (no como variable de entorno comun, para que no
   quede expuesta en el codigo ni en logs):
   ```bash
   firebase functions:secrets:set YOUTUBE_API_KEY
   ```
4. Copiar `functions/.env.example` a `functions/.env` y completar con el
   ID del canal de YouTube de la iglesia:
   ```
   YOUTUBE_CHANNEL_ID=UCxxxxxxxxxxxxxxxxxxxxxxxx
   ```
5. Instalar dependencias y desplegar:
   ```bash
   cd functions
   npm install
   cd ..
   firebase use --add   # si todavia no vinculaste este folder a tu proyecto de Firebase
   firebase deploy --only functions,firestore:rules
   ```

### Probarlo

Una vez desplegado, iniciar una transmision real (o programada) en el
canal configurado y esperar hasta 15 minutos: `live/current` en
Firestore deberia actualizarse solo, y deberia llegar la notificacion
push. Para ver los logs de la funcion: `firebase functions:log`.

### Corrección: pantalla completa no funcionaba embebida en Home

**Síntoma:** al presionar el botón de pantalla completa, el dispositivo
rotaba a horizontal pero el video no ocupaba toda la pantalla (seguían
viéndose el AppBar, el resto del Home, etc.).

**Causa:** `YoutubePlayerBuilder` detecta cuándo activar pantalla
completa midiendo el tamaño de su propio contenedor (usa un
`OrientationBuilder` internamente). En la Etapa 3, quedó envolviendo
solo la tarjeta del video dentro del `ListView` del Home — y esa
tarjeta, por su relación de aspecto 16:9, ya es "más ancha que alta"
incluso con el telefono en modo portrait. El paquete nunca detectaba
correctamente el cambio real de orientación del dispositivo.

**Solución:** se movió la creación del `YoutubePlayerController` y el
`YoutubePlayerBuilder` desde una sección anidada (`live_section.dart`,
eliminado) hacia `HomeScreen` mismo, que ahora envuelve **toda la
pestaña** (no solo el video) cuando hay un Live activo:
- `HomeScreen` — decide si hay Live activo (`liveStateProvider`) y
  delega en `_HomeWithLivePlayer` (controller) o construye
  directamente con un placeholder.
- `features/home/presentation/widgets/live_active_slot.dart` —
  `LiveActiveSlot`: arma el layout responsive (video + detalles),
  recibe el `player` ya construido por `YoutubePlayerBuilder`.
- `features/home/presentation/widgets/live_status_placeholder.dart` —
  `LiveStatusPlaceholder`: los estados sin reproductor (cargando, sin
  transmisión, error).

Ningún cambio en Firestore, en el provider del Live, ni en los flags
del reproductor (`autoPlay`, `mute`, `isLive`) — solo en **dónde** vive
`YoutubePlayerBuilder` en el árbol de widgets.

### Corrección 2: pantalla completa mostraba el AppBar y el NavigationBar

**Síntoma:** con la corrección anterior, la orientación ya cambiaba bien,
pero en pantalla completa seguían visibles el `AppBar` y el
`NavigationBar` (el video quedaba "apretado" entre los dos).

**Causa:** `YoutubePlayerBuilder` solo puede crecer a pantalla completa
dentro de lo que le deja **su propio contenedor**. Tras la corrección 1
envolvía el contenido de la pestaña Home — pero el `AppBar` y el
`NavigationBar` viven en el `Scaffold` de `MainScreen`, un nivel más
arriba, fuera de ese contenedor. Por eso nunca se ocultaban.

**Solución:** se movió el `YoutubePlayerController` y el
`YoutubePlayerBuilder` una vez más, ahora a `MainScreen`, envolviendo el
`Scaffold` **completo** (`ChurchAppBar` + `IndexedStack` de las 4
pestañas + `AppBottomNavigation`) — igual que en la Etapa 2 original,
cuando el Live tenía su propia pantalla. `HomeScreen` volvió a ser
puramente presentacional: recibe `liveSlot` ya armado por `MainScreen`,
no crea el controller ni sabe nada de `YoutubePlayerBuilder`.

**Costo aceptado:** cuando el Live pasa de inactivo a activo (o
viceversa), `MainScreen` se reconstruye entero para poder envolverlo en
`YoutubePlayerBuilder`, así que las otras 3 pestañas (Redes, Privacidad,
Configuración) pierden su estado (scroll, etc.) en ese momento puntual.
Mientras el Live sigue activo o sigue inactivo, no hay reconstrucciones
extra — solo ocurre justo cuando cambia el estado del Live, que no es
frecuente.

## Etapa 3: Rediseño de interfaz, navegación y modo oscuro (ya implementado)

Se reestructuraron las pantallas y la navegación. **No se toco la lógica
de Firestore, del Live (provider/repository/modelo), ni de FCM** — solo
se reempaquetó como se explica abajo.

### Estructura nueva

```
SplashScreen (ruta "/")
  -> MainScreen (ruta "/home")
       Scaffold unico con:
       - ChurchAppBar (logo + nombre, compartido)
       - IndexedStack con las 4 pestañas (preserva el estado de cada una)
       - AppBottomNavigation (NavigationBar de Material 3)
         Home | Redes | Privacidad | Configuración
```

- **`AppRoutes`/`GoRouter`** ahora solo tiene 2 rutas (`/` splash,
  `/home` MainScreen). Redes, Privacidad y Configuración **ya no son
  rutas**: son pestañas dentro de `MainScreen`, controladas por estado
  local simple (no Riverpod: es puramente UI, sigue el mismo criterio
  del proyecto de "no usar Riverpod donde no hace falta").
- **`ChurchAppBar`** (`core/widgets/church_app_bar.dart`) y
  **`AppBottomNavigation`** (`core/widgets/app_bottom_navigation.dart`):
  una sola instancia de cada uno en `MainScreen`, no se repiten por
  pantalla.
- **El Live ya no es una pantalla propia.** Su lógica (provider, estado,
  reproductor, pantalla completa) vive ahora directamente en
  `HomeScreen` y en `features/home/presentation/widgets/` (ver sección
  "Corrección: pantalla completa..." más abajo para el detalle exacto y
  por qué no quedó en un widget anidado). El controller, los flags
  (`autoPlay`, `isLive: true`), y el mecanismo de pantalla completa con
  `YoutubePlayerBuilder` son exactamente los mismos que ya funcionaban.
- **`FcmService`**: al tocar una notificación, ahora navega a `/home`
  en vez de `/live` (esa ruta ya no existe; el Live vive en Home). El
  resto de la lógica (permiso, suscripción al topic, los 3 casos de
  foreground/background/terminated) no cambió.

### Pantallas

- **`SplashScreen`** — logo (círculo con ícono de respaldo, ver abajo) +
  nombre de la iglesia + `LinearProgressIndicator`, fade-in suave, y
  navegación automática a Home después de ~1.6s.
- **`HomeScreen`** — ahora es solo contenido (sin Scaffold propio):
  `LiveSection` → `WelcomeSection` (texto editable en
  `AppConstants.welcomeMessage`) → `SocialPriorityRow` (WhatsApp,
  YouTube, Facebook destacados).
- **`SocialScreen`** — listado completo con `SocialCard` (tarjetas
  grandes) para las 7 redes. Las que no tienen URL configurada
  (`AppConstants.whatsappUrl`, `telegramUrl`, `websiteUrl` — vacías por
  ahora) se muestran atenuadas con "Próximamente" en vez de un link
  roto.
- **`PrivacyPolicyScreen`** (nueva) — texto de placeholder organizado en
  las secciones pedidas (Introducción, Información recopilada, YouTube,
  Firebase, Notificaciones, etc.), desplazable, listo para reemplazar
  por el texto oficial.
- **`SettingsScreen`** (nueva) — switch de modo oscuro.

### Redes sociales: fuente única de datos

`features/social/domain/social_links_data.dart` (`SocialLinksData`)
centraliza la lista completa de redes, construida desde `AppConstants`.
Tanto `HomeScreen` (fila prioritaria) como `SocialScreen` (listado
completo) leen de ahí — agregar o cambiar una URL se hace en un solo
lugar. La lógica de abrir un link (`openSocialLink`, en
`features/social/application/social_actions.dart`) también está
centralizada para no duplicarla entre las dos pantallas.

### Modo oscuro persistente

- `core/theme/theme_mode_provider.dart`: `ThemeModeNotifier`
  (Riverpod `StateNotifier<ThemeMode>`), simple a propósito — un solo
  valor, sin capas extra.
- Persistencia con **`shared_preferences`** (nueva dependencia; no había
  ninguna solución de almacenamiento local en el proyecto todavía, y es
  la opción estándar más liviana para un solo valor como este).
- `main.dart` carga `SharedPreferences.getInstance()` antes de
  `runApp` y lo inyecta al `ProviderContainer` mediante
  `sharedPreferencesProvider.overrideWithValue(prefs)`.
- `AppTheme.light`/`AppTheme.dark` (ya existían) no cambiaron — solo
  `MaterialApp.router` ahora usa `ref.watch(themeModeProvider)` en vez
  de tener `ThemeMode.system` fijo.

### Logo de la iglesia (importante)

**No existía ningún archivo de logo en el proyecto**, y no se inventó
uno ficticio. `ChurchAppBar` y `SplashScreen` usan un `CircleAvatar`
con `Icon(Icons.church)` como respaldo visual. Para poner el logo real:

1. Colocar el archivo en `assets/images/logo.png` (o el nombre que
   prefieras).
2. En `pubspec.yaml`, descomentar:
   ```yaml
   assets:
     - assets/images/
   ```
3. Actualizar `AppConstants.churchLogoAsset` con la ruta correcta (ya
   apunta a `assets/images/logo.png` por defecto).
4. En `ChurchAppBar` y `SplashScreen`, reemplazar el `child: Icon(...)`
   del `CircleAvatar` por `backgroundImage:
   const AssetImage(AppConstants.churchLogoAsset)`.

### Verificación (checklist del pedido original)

- [x] Sin rutas/imports rotos (se revisaron todos los paths relativos
      nuevos y se verificó que no quedan referencias a `/live`,
      `/social` ni a `live_screen.dart`).
- [x] Navegación: Splash → Home automático; los 4 tabs cambian sin
      perder estado (`IndexedStack`).
- [x] Modo oscuro: switch en Configuración, persistente entre
      reinicios.
- [x] Logo: ícono de respaldo consistente (no hay logo real todavía,
      ver arriba).
- [x] Bottom nav: único, en `MainScreen`, con el tab activo destacado.
- [x] Home muestra el Live (misma lógica de antes, solo reempaquetada).
- [x] Redes sociales funcionan (con manejo de "Próximamente" para las
      no configuradas).
- [x] Política de privacidad con scroll.
- [x] Configuración con el switch de modo oscuro.
- [x] Splash Screen ya no es una pantalla blanca.

No se pudo correr `flutter analyze`/`pub get` real (este entorno no
tiene el SDK de Flutter instalado): la verificación fue una revisión
manual de cada import, tipo y widget usado. Correr
`flutter clean && flutter pub get && flutter run` para confirmar de tu
lado.

## Panel administrativo — Etapa 1: Google Sign-In + autorización (ya implementado)

Primer paso de un sistema de administración más amplio (ver plan
completo abajo). Esta etapa **solo** cubre: login con Google y
verificación de que esa cuenta está autorizada como administrador. El
panel real (editar iglesia, redes, Live, notificaciones) es la Etapa 4.

### Actualización de versiones de Firebase (importante)

`firebase_auth` (necesario para esta etapa) solo es compatible con
`firebase_core` 4.x. El proyecto estaba en la generación 3.x/5.x/15.x,
así que se actualizó todo el stack de Firebase junto (no se puede
actualizar un paquete de Firebase sin los demás — deben quedar en la
misma generación):

```yaml
firebase_core: ^4.8.0        # antes ^3.3.0
cloud_firestore: ^6.4.0      # antes ^5.2.0
firebase_messaging: ^16.2.1  # antes ^15.0.4
firebase_auth: ^6.5.0        # nuevo
google_sign_in: ^7.2.0       # nuevo — API rediseñada en 7.x
                              # (GoogleSignIn.instance.authenticate(),
                              # no la vieja GoogleSignIn().signIn())
```

Nada del código de Firestore/Live/FCM que ya funcionaba se modificó —
son bumps de versión de las dependencias, no reescrituras. Aun así,
probá que Live y las notificaciones sigan funcionando después de
actualizar (ver "Cómo probar esta etapa" abajo).

### Archivos nuevos

```
lib/features/admin/
├── domain/
│   ├── admin_user.dart        # modelo del documento admins/{uid}
│   └── admin_auth_state.dart  # SignedOut / Unauthorized / Authorized(admin)
├── data/
│   └── admin_repository.dart  # lee admins/{uid} en Firestore (solo lectura)
├── application/
│   ├── auth_service.dart      # Google Sign-In (API 7.x) + Firebase Auth
│   └── auth_providers.dart    # providers de Riverpod
└── presentation/
    ├── admin_login_page.dart  # AdminLoginPage
    └── admin_panel_page.dart  # AdminPanelPage (placeholder de esta etapa)
```

### Archivos modificados

- `pubspec.yaml` — versiones de Firebase + `firebase_auth` + `google_sign_in`.
- `lib/core/router/app_routes.dart` — se agregaron `adminLogin` (`/admin`)
  y `adminPanel` (`/admin/panel`). Splash/Home no cambiaron.
- `lib/core/router/app_router.dart` — se agregaron las 2 rutas nuevas.
- `lib/features/settings/presentation/settings_screen.dart` — se agregó
  la sección "Administración" con un `ListTile` que navega a
  `/admin`. El resto (modo oscuro) no se tocó.
- `lib/main.dart` — se preparó (comentado, igual que el resto de
  Firebase) `AuthService.ensureGoogleSignInInitialized()`.
- `firestore.rules` — se agregó la regla de `admins/{uid}`: cada usuario
  autenticado solo puede leer **su propio** documento (para poder
  comprobar si es admin), nunca la colección completa ni el de otro uid.
  Nadie puede escribir desde el cliente. La regla de `live/{docId}` no
  se tocó.

### Cambios en Firebase Console (a hacer de tu lado)

1. **Authentication → Sign-in method** → habilitar el proveedor **Google**.
2. **Obtener el SHA-1 de debug** (necesario para que Google Sign-In
   funcione en Android, incluso en modo debug):
   ```bash
   cd android
   ./gradlew signingReport
   ```
   Buscar el bloque `Variant: debug` → copiar el valor de `SHA1`.
3. En Firebase Console → ⚙️ Configuración del proyecto → tu app Android
   → **Agregar huella digital** → pegar ese SHA-1.
4. Descargar el `google-services.json` actualizado (botón en la misma
   pantalla) y reemplazar el que tenés en `android/app/google-services.json`.
5. Crear manualmente el primer administrador:
   - Corré la app, andá a Configuración → Administración → Continuar
     con Google, iniciá sesión. Vas a ver "No tienes permisos" — es
     esperado, todavía no existe el documento.
   - En Firebase Console → Authentication → Users, copiá tu **UID**.
   - En Firestore → crear colección `admins` → documento con ese UID
     exacto como ID → campos:
     ```
     email: "tu correo"        (string)
     name: "tu nombre"          (string)
     photoUrl: ""                (string, opcional)
     active: true                 (boolean)
     role: "admin"                 (string)
     createdAt: <timestamp actual>
     ```
   - Volvé a intentar el login: ahora debería entrar al panel.

**Nota sobre release/SHA-1 de producción**: todo lo anterior es para
**debug**. Antes de publicar en Google Play vas a necesitar repetir el
paso 2-4 con el SHA-1 (y SHA-256) de tu **keystore de release** — eso
lo vemos en la Etapa 10 (release + AAB), como pediste en tu plan
original. Por ahora, con el SHA-1 de debug alcanza para desarrollar y
probar esta etapa.

### Comandos a ejecutar

```bash
flutter clean
flutter pub get
flutter run
```

### Cómo probar esta etapa

1. Confirmar que Live y las notificaciones siguen funcionando igual que
   antes (para descartar que la actualización de versiones de Firebase
   haya roto algo).
2. Usuario normal: abrir la app, no debe pedir login en ningún momento
   para lo público (Home, Redes, Privacidad).
3. Ir a Configuración → Administración → Continuar con Google.
4. Con una cuenta que **no** esté en `admins`: debe mostrar "No tienes
   permisos para acceder al panel administrativo" y volver al estado
   de no-sesión (se cierra sesión sola).
5. Con la cuenta que sí agregaste a `admins` (paso 5 de arriba): debe
   entrar directo al `AdminPanelPage` (placeholder) mostrando tu nombre,
   correo y foto de Google.
6. Botón de cerrar sesión (ícono en el AppBar del panel): debe volver a
   pedir login si intentás entrar de nuevo.
7. Cerrar la app completamente y volver a abrirla estando logueado como
   admin: no debería tener que loguearse de nuevo (Firebase Auth
   persiste la sesión).

**No avanzo a la Etapa 2 hasta que confirmes que esta funciona
correctamente de tu lado**, tal como pediste.

## Panel administrativo — Etapa 2: Configuración de la iglesia vía Firestore (ya implementado)

Conecta la app pública a `settings/church` en Firestore. **No** incluye
el formulario de edición — eso es la Etapa 4. Por ahora, el documento
se crea/edita a mano en Firebase Console.

### Archivos nuevos

```
lib/features/church/
├── domain/church_settings.dart              # modelo del documento settings/church
├── data/church_settings_repository.dart      # lee settings/church (solo lectura en esta etapa)
└── application/church_settings_providers.dart # providers de Riverpod
lib/core/widgets/church_logo_avatar.dart       # avatar compartido: logo real o icono de respaldo
```

### Archivos modificados

- `lib/core/widgets/church_app_bar.dart` — ahora lee nombre y logo desde
  `churchSettingsProvider`, con reserva a `AppConstants.churchName` y el
  icono de respaldo.
- `lib/features/splash/presentation/splash_screen.dart` — mismo cambio.
- `lib/features/home/presentation/widgets/welcome_section.dart` — ahora
  muestra `settings/church.description`, con reserva a
  `AppConstants.welcomeMessage`.
- `lib/core/constants/app_constants.dart` — se quitó `churchLogoAsset`
  (ya no hace falta un asset empaquetado: el logo ahora se administra
  vía Firestore) y `churchDescription` (no se usaba en ningún widget).
  `churchName` y `welcomeMessage` quedan como valores de reserva.
- `firestore.rules` — se agregó la regla de `settings/church` (lectura
  pública, escritura solo para administradores) y una función
  reutilizable `isAdmin()` que las próximas colecciones administrables
  (`settings/live`, etc.) van a reutilizar sin repetir la lógica.

### Cómo probar esta etapa

1. En Firestore, crear la colección `settings` con el documento
   `church` y estos campos (podés dejar varios vacíos, la UI ya maneja
   eso):
   ```
   churchName: "Nombre real de tu iglesia"   (string)
   description: "Un texto de bienvenida real" (string)
   logoUrl: "https://.../tu-logo.png"          (string, opcional)
   bannerUrl: ""                                (string)
   phone: ""
   whatsapp: ""
   email: ""
   address: ""
   website: ""
   ```
   (Los campos `updatedAt`/`updatedBy` los va a completar el panel en la
   Etapa 4 — no hace falta agregarlos a mano ahora.)
2. Reiniciar la app: el Splash, el AppBar y el texto de bienvenida del
   Home deberían mostrar ya el nombre/logo/descripción reales, sin
   recompilar nada.
3. Cambiar `churchName` en Firestore mientras la app está abierta: debe
   actualizarse solo (es un stream en tiempo real), en el AppBar y en
   el Splash la próxima vez que se vea.
4. Borrar el documento (o dejar `churchName` vacío): la app debe volver
   a mostrar "Nombre de la Iglesia" (el valor de reserva), no quedar en
   blanco ni mostrar un error.
5. Confirmar que un usuario **no autenticado** puede seguir viendo todo
   esto sin login (lectura pública).

**No avanzo a la Etapa 3 (redes sociales dinámicas) hasta que
confirmes que esta funciona correctamente.**

## Panel administrativo — Etapa 3: Redes sociales dinámicas (ya implementado)

Reemplaza la lista estática de redes (que vivía en `AppConstants`) por
la colección `social` en Firestore. **No** incluye la pantalla para
activar/desactivar redes ni cambiar URLs — eso es la Etapa 4. Por
ahora, cada documento se crea/edita a mano en Firebase Console.

### Nota importante: Telegram

Tu estructura de Firestore pedida (punto 6) lista exactamente 6 redes:
facebook, instagram, tiktok, youtube, whatsapp, website. La versión
anterior (estática, Etapa 3 del rediseño de interfaz) incluía también
Telegram en la pantalla de Redes. Como tu spec de Firestore no lo
contempla, **lo saqué del sistema dinámico** para seguir tu estructura
exacta. Avisame si querés que lo agregue como una 7ma red.

### Archivos nuevos

```
lib/features/social/
├── domain/social_network_key.dart        # catalogo: id de Firestore + nombre + icono por red
├── data/social_links_repository.dart      # lee la coleccion `social`, filtra enabled+url
└── application/social_links_providers.dart # providers de Riverpod
```

### Archivos modificados

- `lib/features/social/presentation/social_screen.dart` — ahora
  consume `socialLinksProvider` con los 4 estados pedidos: cargando,
  con datos, vacío ("Todavía no hay redes sociales configuradas.") y
  error.
- `lib/features/social/presentation/widgets/social_priority_row.dart` —
  filtra la misma lista a WhatsApp/YouTube/Facebook; si ninguna de esas
  3 está activa, no muestra nada (ni el título "Nuestras redes").
- `lib/features/social/presentation/widgets/social_card.dart` —
  simplificada: ya no existe el estado atenuado "Próximamente" (la
  lista que recibe ya viene filtrada, esas redes nunca llegan a
  esta tarjeta).
- `lib/features/home/presentation/home_screen.dart` — el título
  "Nuestras redes" se movió adentro de `SocialPriorityRow` (así se
  oculta junto con la fila cuando no hay nada que mostrar).
- `lib/core/constants/app_constants.dart` — se quitaron las URLs
  estáticas de redes (`whatsappUrl`, `facebookUrl`, etc.): ya no tienen
  uso, todo viene de Firestore.
- **Archivo eliminado**: `lib/features/social/domain/social_links_data.dart`
  (reemplazado por `social_links_repository.dart` + `social_network_key.dart`).
- `firestore.rules` — se agregó la regla de `social/{networkId}`
  (lectura pública, escritura solo para administradores vía `isAdmin()`).

### Cómo probar esta etapa

1. En Firestore, crear la colección `social` con estos documentos
   (podés dejar algunos sin crear — simplemente no aparecerán):
   ```
   social/whatsapp   { enabled: true, url: "https://wa.me/59170000000" }
   social/youtube    { enabled: true, url: "https://youtube.com/@tu_canal" }
   social/facebook   { enabled: true, url: "https://facebook.com/tu_pagina" }
   social/instagram  { enabled: false, url: "" }
   social/tiktok     { enabled: false, url: "" }
   social/website    { enabled: false, url: "" }
   ```
2. En el Home: debería aparecer la fila "Nuestras redes" con WhatsApp,
   YouTube y Facebook (las 3 activas del ejemplo).
3. En la pestaña Redes: deberían aparecer esas mismas 3, sin Instagram,
   TikTok ni sitio web (están `enabled: false`).
4. Cambiar `enabled` de Instagram a `true` con una URL real: debería
   aparecer sola en la pestaña Redes (tiempo real), sin reiniciar la
   app.
5. Poner `enabled: false` en las 3 redes prioritarias (WhatsApp,
   YouTube, Facebook): la sección "Nuestras redes" del Home debe
   desaparecer por completo, sin dejar un hueco vacío raro.
6. Borrar toda la colección `social`: la pestaña Redes debe mostrar
   "Todavía no hay redes sociales configuradas." (no un error, no una
   pantalla en blanco).

**No avanzo a la Etapa 4 (Panel administrativo) hasta que confirmes
que esta funciona correctamente.**

## Panel administrativo — Etapa 4: Panel administrativo — Iglesia y Redes sociales (ya implementado)

Construye el panel real. **Iglesia** y **Redes sociales** ya son
funcionales (escriben a Firestore). **YouTube Live** y
**Notificaciones** quedan marcadas "Próximamente" en el menú — son las
Etapas 5 a 7 de tu plan, todavía no implementadas.

### Corrección encontrada antes de empezar esta etapa

Al revisar el proyecto para arrancar la Etapa 4, encontré que varios
archivos de la Etapa 3 (redes sociales dinámicas) habían quedado con
una versión anterior/inconsistente del código — mostraban las redes no
configuradas atenuadas con "Próximamente" en vez de ocultarlas por
completo, que era el comportamiento que ya habíamos acordado e
implementado. Los corregí todos antes de seguir
(`social_network_key.dart`, `social_links_repository.dart`,
`social_links_providers.dart`, `social_screen.dart`,
`social_priority_row.dart`, `social_card.dart`,
`social_actions.dart`). Si notás algo raro en el comportamiento de
redes sociales de tu lado, probablemente sea justo esto — probalo de
nuevo con este paquete.

### Archivos nuevos

```
lib/features/admin/presentation/
├── admin_church_settings_page.dart  # formulario: editar settings/church
└── admin_social_links_page.dart      # una tarjeta por red: switch + URL + guardar
```

### Archivos modificados

- `lib/features/church/data/church_settings_repository.dart` — se
  agregó `saveChurchSettings()`.
- `lib/features/social/data/social_links_repository.dart` — se agregó
  `watchAllForAdmin()` (todas las redes, configuradas o no, para el
  formulario) y `saveNetwork()`.
- `lib/features/social/application/social_links_providers.dart` — se
  agregó `adminSocialLinksProvider`.
- `lib/features/admin/presentation/admin_panel_page.dart` — reescrita:
  ya no es un placeholder, es el menú real de 4 secciones (Iglesia,
  Redes sociales funcionales; YouTube Live, Notificaciones marcadas
  "Próximamente").
- `lib/core/router/app_routes.dart` / `app_router.dart` — se agregaron
  `adminChurchSettings` (`/admin/panel/iglesia`) y `adminSocialLinks`
  (`/admin/panel/redes`).

No hubo que tocar `firestore.rules`: las reglas de escritura para
`settings/church` y `social/{networkId}` (función `isAdmin()`) ya
estaban listas desde las Etapas 2 y 3, anticipando esta etapa.

### Cómo probar esta etapa

1. Entrar al panel (Configuración → Administración → login).
2. **Iglesia**: debería cargar los valores actuales (los que
   configuraste a mano en la Etapa 2). Cambiar el nombre, guardar, y
   confirmar que se actualiza en el Home/AppBar/Splash sin recompilar.
3. Dejar el campo "Nombre de la iglesia" vacío e intentar guardar: debe
   mostrar "Campo obligatorio" y no guardar (es el único campo
   requerido).
4. **Redes sociales**: debería mostrar las 6 tarjetas, con el estado
   actual de cada una (las que configuraste en la Etapa 3 ya
   activadas). Activar Instagram con una URL y guardar: debe aparecer
   en la pestaña pública de Redes sin recompilar.
5. Desactivar una red y guardar: debe desaparecer de la pestaña pública
   inmediatamente.
6. Confirmar que un usuario que **no** es administrador no puede llegar
   a estas pantallas (ni siquiera con la URL directa, si tu build la
   expusiera) — las reglas de Firestore deben rechazar cualquier
   intento de escritura si no está autenticado como admin autorizado.

**No avanzo a la Etapa 5 (YouTube Live manual) hasta que confirmes que
esta funciona correctamente.**

## Panel administrativo — Etapa 5: YouTube Live manual (ya implementado)

### Decisión de arquitectura (importante)

Tu spec pedía un documento nuevo `settings/live`. En cambio, el panel
escribe en el **mismo** `live/current` que ya usa toda la app desde el
principio del proyecto (reproductor, Home, pantalla completa, y la
Cloud Function automática que consulta YouTube Data API) — para no
tener dos fuentes de verdad compitiendo por decidir qué Live mostrar.
Ambos caminos (Cloud Function automática + panel manual) escriben al
mismo lugar. Se mantuvo el nombre de campo `isLive` (no `enabled`,
como pedía tu spec) porque así ya lo usa la Cloud Function que
funciona — renombrarlo la hubiera roto.

**Todavía no envía notificaciones**: guardar con "Notificar usuarios"
activado solo guarda la preferencia (`notifyUsers`) — el envío real
con protección contra duplicados es la Etapa 6.

### Archivos nuevos

```
lib/features/admin/presentation/admin_live_settings_page.dart
```

### Archivos modificados

- `lib/features/live/domain/live_info.dart` — se agregaron
  `description`, `notifyUsers`, `scheduledAt` (todos con default
  seguro, no rompen los documentos existentes que no los tengan).
- `lib/features/live/data/live_repository.dart` — se agregaron
  `saveLiveSettings()` y `finalizeLive()`.
- `lib/features/admin/presentation/admin_panel_page.dart` — "YouTube
  Live" pasó de "Próximamente" a una sección real.
- `lib/core/router/app_routes.dart` / `app_router.dart` — se agregó
  `adminLiveSettings` (`/admin/panel/live`).
- `firestore.rules` — la regla de `live/{docId}` pasó de
  `allow write: if false` a `allow write: if isAdmin()` (la Cloud
  Function, que usa Admin SDK, sigue pudiendo escribir sin importar
  esta regla; ahora además un administrador autenticado también puede).

**Este cambio de regla también hay que desplegarlo**:
```bash
firebase deploy --only firestore:rules
```

### Cómo probar esta etapa

1. Panel → YouTube Live: debería cargar el Video ID/título actuales
   (los que puso la Cloud Function automática, si corrió al menos una
   vez, o el documento de prueba).
2. Cambiar el Video ID a mano, activar "Activar Live", guardar: el Home
   debería mostrar ese video en vivo, con reproductor y pantalla
   completa funcionando igual que siempre.
3. Botón "Finalizar transmisión": debe pedir confirmación, y al
   confirmar, el Home debe volver a "no hay transmisión en vivo".
4. Dejar "Video ID" vacío e intentar guardar: debe mostrar "Campo
   obligatorio".
5. Confirmar que la Cloud Function automática (`checkYoutubeLive`, cada
   15 min) sigue funcionando sin conflictos si la dejás activa: si
   detecta un Live real, sobreescribe lo que hayas puesto a mano (es
   el mismo documento, gana quien escribió último — esto es esperado,
   no un bug).

**No avanzo a la Etapa 6 (notificación automática del Live) hasta que
confirmes que esta funciona correctamente.**

## Panel administrativo — Etapa 6: Notificación automática del Live (ya implementado)

Conecta el envío real de la notificación, con protección contra
duplicados, cubriendo **ambos** caminos que pueden activar un Live
(la Cloud Function automática de YouTube Data API, y el panel
administrativo manual de la Etapa 5) desde un solo lugar.

### Cómo evita duplicados (tu punto 13)

Se agregó el campo `notifiedVideoId` a `live/current`: guarda el
último `videoId` que ya generó una notificación. El nuevo trigger
(`onLiveDocWritten`, se dispara con cualquier escritura al documento)
solo envía si:
```
isLive == true
AND notifyUsers == true
AND videoId != "" 
AND videoId != notifiedVideoId
```
Después de enviar, actualiza `notifiedVideoId = videoId`. Así, si el
admin cambia solo el título, o la Cloud Function actualiza `updatedAt`
cada 15 minutos, **no** se reenvía la notificación — solo cuando el
`videoId` cambia de verdad respecto al último notificado.

### Unificación importante

Antes, el envío de FCM vivía *dentro* de `syncLiveStatus` (la función
programada), sin considerar al panel administrativo. Como ahora los dos
caminos escriben al mismo documento, moví el envío a un trigger de
Firestore separado que reacciona a **cualquier** escritura,
sin importar quién la hizo. `syncLiveStatus` ahora solo marca
`notifyUsers: true` cuando detecta un Live genuinamente nuevo, y deja
que el trigger decida si corresponde enviar.

### Archivos nuevos

```
functions/src/liveNotify.ts   # el trigger + la logica de deduplicacion
```

### Archivos modificados

- `functions/src/liveSync.ts` — ya no envía FCM directamente; marca
  `notifyUsers: true` cuando detecta un Live nuevo.
- `functions/src/index.ts` — se agregó el export `onLiveDocWritten`
  (`onDocumentWritten` sobre `live/current`).
- `lib/features/notifications/fcm_service.dart` — al tocar una
  notificación, ahora lee `data.type` (`"live"` o `"general"`, ver tu
  punto 16) antes de navegar. Hoy ambos casos llevan a Home (porque el
  Live vive ahí), pero la estructura ya queda lista para cuando existan
  pantallas distintas por tipo — no vas a tener que reescribir este
  método en la Etapa 7.

### Desplegar

```bash
cd functions
npm install
cd ..
firebase deploy --only functions
```
(`onLiveDocWritten` es una función nueva — no hace falta redeploy de
`firestore:rules` esta vez.)

### Cómo probar esta etapa

1. Panel → YouTube Live: poner un Video ID, activar "Activar Live" y
   "Notificar usuarios", guardar. Debería llegar la notificación push
   (probá los 3 estados de la app: abierta, en segundo plano, cerrada).
2. Sin cambiar el Video ID, editar solo el título y guardar de nuevo:
   **no** debería llegar una segunda notificación.
3. Cambiar el Video ID a otro distinto (simulando un Live nuevo) y
   guardar: sí debería llegar una notificación nueva.
4. Revisar `firebase functions:log` y confirmar que `onLiveDocWritten`
   corrió en cada caso, y que se saltó el envío cuando correspondía
   (verás el log de `checkYoutubeLive` corriendo cada 15 min también,
   sin interferir).

**No avanzo a la Etapa 7 (notificaciones manuales independientes)
hasta que confirmes que esta funciona correctamente.**

## Panel administrativo — Etapa 7: Notificaciones manuales (ya implementado)

Cierra el bloque de notificaciones: el admin puede mandar un aviso a
todos los usuarios en cualquier momento, sin que dependa del Live para
nada (funciona aunque no exista, esté desactivado, o ya terminó).

### Por qué una Cloud Function callable (y no una escritura a Firestore)

Enviar FCM requiere el Admin SDK, que nunca debe vivir en Flutter. A
diferencia de Iglesia/Redes/Live (donde el cliente escribe a Firestore
y las *reglas* deciden si puede), acá no hay ninguna escritura a
Firestore que proteger — es una acción (enviar), no un dato. Por eso
usé una **Cloud Function callable** (`sendManualNotification`), que
verifica DOS cosas del lado del servidor antes de enviar nada:
1. Que haya alguien autenticado.
2. Que ese uid esté en `admins/{uid}` con `active == true` — la misma
   verificación que hace la app, pero repetida en el servidor, porque
   un usuario malicioso podría intentar invocar la función directamente
   sin pasar por la UI (las reglas de Firestore no protegen esto, al no
   ser una escritura a Firestore).

### Decisión sobre el topic

Tu spec mencionaba `all_users` como topic de ejemplo. Reutilicé el
topic que ya existe (`live_notifications`, al que todo usuario ya
queda suscrito automáticamente al abrir la app por primera vez) en vez
de crear uno nuevo — evita una segunda suscripción del lado de Flutter
para lograr exactamente lo mismo ("todos los usuarios de la app"). Lo
que diferencia una notificación de Live de una general es el campo
`type` en el payload (`"live"` vs `"general"`), no el topic.

### Dependencia nueva

```yaml
cloud_functions: ^4.7.2
```
Misma generación de FlutterFire que el resto (`firebase_core ^4.8.0`).

### Archivos nuevos

```
functions/src/sendNotification.ts                       # la Cloud Function callable
lib/features/admin/application/notification_service.dart   # invoca la funcion desde Flutter
lib/features/admin/application/notification_providers.dart # providers de Riverpod
lib/features/admin/presentation/admin_notification_page.dart # AdminNotificationPage
```

### Archivos modificados

- `functions/src/index.ts` — se agregó el export de `sendManualNotification`.
- `lib/features/admin/presentation/admin_panel_page.dart` — "Notificaciones"
  pasó de "Próximamente" a una sección real; se quitó `_ComingSoonTile`
  (ya no queda ninguna sección pendiente en el panel).
- `lib/core/router/app_routes.dart` / `app_router.dart` — se agregó
  `adminNotifications` (`/admin/panel/notificaciones`).
- `pubspec.yaml` — se agregó `cloud_functions`.

### Desplegar

```bash
cd functions
npm install
cd ..
flutter pub get
firebase deploy --only functions
```

### Cómo probar esta etapa

1. Panel → Notificaciones → completar título y mensaje → "Enviar
   notificación" → debe pedir confirmación ("¿Deseas enviar esta
   notificación a todos los usuarios?").
2. Confirmar: debe mostrar "Notificación enviada correctamente." y
   llegar el push a los dispositivos (probá los 3 estados: abierta, en
   segundo plano, cerrada).
3. Título o mensaje vacío: debe mostrar "Campo obligatorio" y no dejar
   enviar.
4. Confirmar que esto funciona **incluso con el Live desactivado o sin
   configurar** — no depende de `live/current` para nada.
5. Como prueba de seguridad: si tenés forma de probarlo, confirmar que
   un usuario autenticado que **no** es admin recibe un error de
   "permission-denied" al intentar invocar la función (no debería ni
   siquiera poder llegar a esta pantalla desde la UI, pero la
   protección real está en el servidor, no en que la UI la oculte).

**Con esto se completan las Etapas 1 a 7 de tu plan.** Quedan las
Etapas 8 (Cloud Functions + seguridad — en gran parte ya cubierta a lo
largo del camino, pero vale una revisión final dedicada), 9 (pruebas
completas) y 10 (release + AAB + Google Play). Avisame cómo seguimos.

## Diagnóstico: las Cloud Functions nunca se desplegaron (plan Blaze requerido)

**Causa raíz de todos los problemas de notificaciones**: Firebase
Functions 2ª generación (lo que usa este proyecto) despliega por
debajo usando Cloud Run + Cloud Build + Artifact Registry, que no
existen en el plan Spark (gratuito) — sin importar cuán simple sea la
función. `firebase deploy --only functions` falla en el primer paso
del proceso, así que **ninguna de las 3 funciones se desplegó nunca**:
`checkYoutubeLive`, `onLiveDocWritten`, `sendManualNotification` viven
únicamente en `functions/src/`, nunca corrieron en Firebase real.

Confirmarlo: `firebase functions:list` (o Firebase Console → Functions)
debería mostrar la lista vacía.

Esto explica exactamente:
- Por qué no llegan notificaciones automáticas del Live (`onLiveDocWritten` nunca corrió).
- Por qué el mensaje personalizado devuelve `NOT FOUND`: es el código
  de error exacto que da Cloud Functions cuando la ruta HTTP de la
  función invocada **no existe en el servidor** — no es un problema de
  nombre, región ni autenticación.

**Verificado, no es un problema de seguridad**: revisé todo `lib/` con
búsqueda de texto — la app Flutter no contiene ninguna Server Key,
credencial de Admin SDK ni secreto. `fcm_service.dart` solo recibe;
`notification_service.dart` solo invoca la Cloud Function callable
(patrón correcto). El problema es 100% que el backend nunca se
desplegó, no una fuga de credenciales.

### Tabla de dependencias

| Funcionalidad | ¿Necesita Cloud Functions? | Estado real |
|---|---|---|
| Ver info pública / login admin / editar iglesia-redes-Live | No | ✅ Funciona |
| Detectar un Live nuevo en YouTube | No obligatoriamente (posible con API key restringida desde Flutter) | ❌ Nunca corrió |
| **Enviar** la notificación push (automática o manual) | **Sí, siempre** — requiere Admin SDK, que nunca debe vivir en el cliente | ❌ Nunca corrió — origen del `NOT FOUND` |
| Recibir notificaciones en la app | No | ✅ Código listo, pero nada le llega |

### Opciones mientras no tengas Blaze

1. **Envío manual desde Firebase Console** (hoy, $0, sin código):
   Firebase Console → Cloud Messaging → "Redactar notificación" →
   enviar al topic `live_notifications`. Es la única opción que
   funciona ahora mismo tal cual está el proyecto — cubre avisos del
   Live y mensajes generales, pero desde el navegador, no desde la app.
2. **Activar Blaze** (recomendado para producción): es pago-por-uso
   **sin costo de suscripción** — para el tráfico de una app de
   iglesia, el uso real casi con certeza queda dentro de la capa
   gratuita mensual (costo esperado: $0.00/mes). Google pide una
   tarjeta como prevención de fraude, no como garantía de cobro; una
   tarjeta virtual/prepaga sirve igual. Todo el código en `functions/`
   ya está listo — activar Blaze y correr `firebase deploy --only
   functions` alcanza, sin cambiar nada de código.
3. **Servidor gratuito fuera de Firebase** (sin Blaze, sin tarjeta):
   por ejemplo, un GitHub Action programado con el Admin SDK. Evita
   Blaze por completo, pero suma una plataforma nueva que mantener. No
   implementado — avisame si querés que lo arme.

### Cambio aplicado mientras tanto

- `admin_notification_page.dart`: ahora explica claramente cuando el
  error es "función no desplegada" (código `not-found`/`unavailable`)
  en vez de mostrar el error crudo, y tiene un aviso visible antes de
  escribir el mensaje.
- `admin_live_settings_page.dart`: el subtítulo de "Notificar usuarios"
  ahora dice la verdad (depende de Blaze), no que "se activa en la
  próxima etapa".

### Cómo probar (una vez que elijas una opción)

1. FCM token/permiso: al abrir la app por primera vez, debe pedir
   permiso de notificaciones (Android 13+).
2. Con la opción elegida activa, enviar una notificación de prueba y
   confirmar recepción con la app abierta, en segundo plano, y cerrada.
3. Tocar la notificación: debe abrir la app en Home.
4. Con un usuario NO administrador: confirmar que no puede llegar a
   `AdminNotificationPage` (ya protegido por `AdminGuard`, Etapa 8) ni,
   si de algún modo invocara la función directamente, que reciba
   `permission-denied` (verificado del lado del servidor en
   `sendNotification.ts`, independiente de la UI).

### Para producción / Google Play

La opción 1 (Console manual) **no es aceptable para producción** — no
escala, depende de que alguien esté frente a una computadora cada vez.
Para publicar en Google Play con notificaciones funcionando de verdad,
la opción 2 (Blaze) es la recomendada: es la arquitectura que ya
construimos en las Etapas 6-7, correctamente diseñada y seguirá
funcionando sin cambios de código en cuanto el plan lo permita.

Como buena parte de la seguridad ya se fue construyendo incrementalmente
en las Etapas 1-7, esta etapa fue principalmente una **auditoría de
punta a punta**, no una reescritura. Encontré y cerré 1 gap real, y
agregué 1 cosa que faltaba por completo (el `.gitignore` del proyecto).

### Gap encontrado y cerrado: pantallas del panel sin guarda propia

**El problema**: `AdminPanelPage` (el menú) verificaba autorización
antes de mostrarse, pero las 5 pantallas a las que navega (Iglesia,
Redes, Live, Notificaciones) no lo hacían por su cuenta — confiaban en
que solo se llegaba a ellas navegando desde el menú. Si alguien
llegaba directo a la ruta (por ejemplo, `/admin/panel/iglesia` via
deep link o navegación programática), iba a **ver el formulario**
igual, aunque no pudiera guardar nada de verdad — eso ya lo bloqueaban
las reglas de Firestore y la Cloud Function, del lado del servidor.

No era una fuga de datos (nada se podía escribir sin ser admin de
verdad), pero tampoco es el estándar "profesional" que pediste.

**La solución**: `lib/features/admin/presentation/widgets/admin_guard.dart`
(`AdminGuard`) — un solo widget reutilizable que verifica
`adminAuthStateProvider` y redirige al login si no corresponde. Se
envuelve **una sola vez, en `app_router.dart`**, alrededor de las 5
rutas del panel — así ninguna pantalla nueva que se agregue al panel
en el futuro puede olvidarse de este chequeo (queda en el router, no
en cada pantalla). `AdminPanelPage` se simplificó para ya no tener su
propia copia de esta lógica.

### Faltaba por completo: `.gitignore` del proyecto Flutter

Como este proyecto se armó archivo por archivo (nunca se corrió
`flutter create`), nunca tuvo el `.gitignore` que ese comando genera
automáticamente. Lo agregué en la raíz, con el contenido estándar de
Flutter más 2 cosas específicas de seguridad para este proyecto:
- `android/key.properties`, `**/*.keystore`, `**/*.jks` — nunca se
  comitea la firma de release (relevante para la Etapa 10).
- `.env` / `.env.*` (excepto `.env.example`) — ya existía en
  `functions/.gitignore`, ahora también cubierto a nivel raíz.

### Aclaración importante: qué SÍ es seguro comitear

Por las dudas quede claro (tu punto 33 pedía revisar esto
explícitamente): `google-services.json` y `firebase_options.dart`
**no son secretos** — son configuración pública del cliente, pensada
para empaquetarse dentro de la app (cualquiera que descompile el APK
los puede ver). Lo que protege tu proyecto no es ocultar esos
archivos, son las **reglas de Firestore** y la verificación
server-side en las Cloud Functions — que es justo lo que se audita en
esta etapa. Lo que sí nunca debe comitearse es la clave de firma de
release (`key.properties`, el `.keystore`) y el secret de la YouTube
Data API (que ya vive en Secret Manager, no en el repo).

### Checklist de seguridad (resultado de la auditoría)

- [x] Ninguna regla de Firestore usa `allow read, write: if true`.
- [x] Toda escritura administrativa verifica `request.auth != null` +
      `admins/{uid}.active == true` (función `isAdmin()`, reutilizada
      en `live`, `settings/church` y `social` — no repetida a mano en
      cada una).
- [x] `admins/{uid}`: lectura restringida a leer el propio uid
      únicamente (no se puede enumerar ni leer el de otro admin);
      escritura completamente cerrada desde el cliente.
- [x] Un administrador no puede auto-elevarse ni agregar otros admins
      desde la app — la única forma de agregar un admin es a mano en
      Firebase Console (acceso directo al proyecto, fuera de la
      superficie de ataque de la app). No se implementó ninguna función
      para "agregar admin" porque no se pidió y hubiera sido superficie
      de ataque innecesaria (tu punto 4: "no implementar
      funcionalidades innecesarias todavía").
    - [x] `sendManualNotification` (la única Cloud Function *callable*,
          las demás son trigger/schedule y no se invocan directo)
      verifica auth + admin **del lado del servidor**, independiente
      de que la UI la oculte.
- [x] Sin credenciales hardcodeadas en ningún lugar de `lib/` ni de
      `functions/src/` (confirmado por búsqueda en todo el código).
      El único secret real (`YOUTUBE_API_KEY`) vive en Secret Manager.
- [x] Ahora también: ninguna pantalla del panel se muestra sin
      verificar autorización primero (el gap que se cerró arriba).

### Nada que desplegar todavía

Los cambios de esta etapa son solo Flutter (`AdminGuard`,
`.gitignore`) — no hay reglas ni funciones nuevas que desplegar. Basta
con:
```bash
flutter clean && flutter pub get && flutter run
```

### Cómo probar esta etapa

1. Cerrar sesión del panel, e intentar navegar directo a alguna de las
   5 rutas (`/admin`, `/admin/panel`, `/admin/panel/iglesia`, etc., si
   tenés forma de forzar la navegación, por ejemplo con
   `flutter_deeplinking` de prueba o simplemente llamando
   `context.go(...)` desde un botón temporal): debe redirigir al login
   en vez de mostrar el formulario.
2. Con sesión de admin activa, confirmar que las 5 pantallas siguen
   funcionando exactamente igual que antes (el `AdminGuard` no debería
   cambiar nada de la experiencia normal).
3. Confirmar que `.gitignore` está en la raíz del repo antes de tu
   primer commit/push (si todavía no habías subido esto a un repositorio
   Git, ahora es el momento).

**No avanzo a la Etapa 9 (pruebas completas) hasta que confirmes esta
etapa.**

## Notificaciones "heads-up" (arriba de la pantalla) en Android

**Síntoma reportado**: las notificaciones de otras apps (YouTube,
WhatsApp) aparecen como un banner arriba de la pantalla que se
desvanece solo; las de `iglesia_app` solo se veían en la barra de
estado, había que desplegarla a mano para leer el mensaje.

**Causa**: ese comportamiento ("heads-up") depende de la
**importancia del canal de notificación** en Android — sin un canal de
importancia alta creado explícitamente, FCM usa un canal por defecto
con importancia normal, que no dispara el heads-up.

**Solución** (3 partes; las 2 primeras del lado de Flutter/Functions ya
están hechas, la 3ra requiere un cambio en tu `AndroidManifest.xml`
local):

1. `flutter_local_notifications` — no para mostrar notificaciones
   locales (eso lo sigue haciendo FCM), sino únicamente para **crear**
   el canal de Android con `Importance.high` al iniciar la app.
   - Corrección en el camino: la versión instalada (20.x) tiene un
     breaking change — `initialize()` ahora pide el parámetro nombrado
     `settings:` en vez de posicional. Ya corregido.
   - Corrección en el camino: `resolvePlatformSpecificImplementation`
     devuelve `null` en silencio si no se llama `plugin.initialize()`
     primero — sin eso, el canal nunca se creaba y no había ningún
     error visible. Ya corregido.
2. Las Cloud Functions (`liveNotify.ts`, `sendNotification.ts`) envían
   cada mensaje especificando `android.notification.channelId` con ese
   mismo canal.
3. **Pendiente de tu lado**: agregar en
   `android/app/src/main/AndroidManifest.xml`, dentro de
   `<application>`:
   ```xml
   <meta-data
       android:name="com.google.firebase.messaging.default_notification_channel_id"
       android:value="high_importance_channel" />
   ```
   Sin esto, el log de Android muestra exactamente:
   `Missing Default Notification Channel metadata in AndroidManifest.
   Default value will be used.` — esa advertencia es la confirmación
   de que falta este paso.

### Archivos modificados

- `pubspec.yaml` — se agregó `flutter_local_notifications`.
- `lib/core/constants/app_constants.dart` — `fcmAndroidChannelId` y
  nombre/descripción del canal (deben coincidir exactamente con
  `functions/src/config.ts` y con el valor del paso 3 de arriba).
- `lib/features/notifications/fcm_service.dart` — `_createAndroidChannel()`,
  llamado al inicio de `initialize()`.
- `functions/src/config.ts` — `FCM_ANDROID_CHANNEL_ID` (mismo valor que
  del lado de Flutter).
- `functions/src/liveNotify.ts` y `functions/src/sendNotification.ts` —
  ambos mensajes ahora especifican `android.notification.channelId` y
  `android.priority: "high"`.

### Desplegar

```bash
cd functions && npm install && cd ..
flutter pub get
firebase deploy --only functions
```

### Cómo probar

1. Agregar el `meta-data` del paso 3 en tu `AndroidManifest.xml`.
2. **Desinstalar la app por completo** del dispositivo (no solo
   `flutter run` encima de la instalación anterior) y volver a
   instalar — un canal, una vez creado, no se actualiza solo.
3. Con el teléfono desbloqueado usando otra app, enviar una
   notificación de prueba: debería aparecer como un banner arriba de
   la pantalla, igual que WhatsApp/YouTube.
4. Confirmar que la advertencia `Missing Default Notification Channel
   metadata` ya no aparece en el log.
5. Si enviás la prueba manualmente desde Firebase Console (no desde el
   panel/Cloud Function), puede que el composer no te deje elegir un
   canal específico — con el `meta-data` del paso 3 ya puesto, debería
   funcionar igual, porque ese es justamente el que define el canal
   *por defecto* para cualquier mensaje que no especifique uno propio.

## Radio + TV (modo predeterminado: RADIO)

La pantalla de transmisión (en Inicio) tiene un selector
`[ RADIO ] [ TV ]`. **RADIO es el modo por defecto y arranca sola al abrir
la app.** TV es el Live de YouTube de siempre.

### Reglas que cumple el código

- **Ahorro de datos**: en modo RADIO solo se descarga el audio. No se crea
  el reproductor de YouTube *ni* se escucha el documento del Live en
  Firestore (`MainScreen` ni siquiera hace `ref.watch(liveStateProvider)`
  en ese modo). YouTube se carga únicamente al elegir TV.
- **Radio + YouTube = imposible** (`StreamModeNotifier`):
  - RADIO → TV: primero se apaga la radio por completo (`stop()` espera a
    que audio_service confirme el estado *idle*, es decir, conexión
    cerrada y notificación multimedia quitada) y se la **bloquea**
    (`playbackAllowed = false`). Recién después cambia el modo y se carga
    YouTube.
  - TV → RADIO: cambia el modo → se descarta el reproductor de YouTube
    (WebView liberado) → se espera al fin de ese frame → se desbloquea y
    arranca la radio.
  - El bloqueo cubre también la notificación y los botones de un
    auricular Bluetooth: en modo TV ninguna orden de "play" puede
    encender la radio.
- **Segundo plano**: `just_audio` + `audio_service` (servicio en primer
  plano + notificación multimedia con **Pausar / Reanudar / Detener**).
  Sigue sonando al salir de la app, cambiar de app o bloquear la pantalla.
- **En vivo**: sin barra de duración. Al reanudar tras una pausa se vuelve
  a abrir la conexión para saltar al "ahora" del stream (no reproduce
  audio viejo del buffer).
- Qué muestra la pantalla: *Radio Jesús de Nazaret*, estado (**EN VIVO**
  cuando ya suena, "Conectando...", "En pausa", "Detenida", o el error) e
  indicador de carga mientras conecta.

### Archivos

```
lib/features/radio/
├── domain/radio_status.dart                   # connecting/playing/paused/stopped/error
├── application/radio_audio_handler.dart       # just_audio + audio_service (segundo plano)
├── application/radio_controller.dart          # play/pause/stop + stopForTv/startForRadio
├── application/radio_providers.dart           # providers de Riverpod
└── presentation/radio_player_view.dart        # UI de la radio
lib/features/stream/
├── domain/stream_mode.dart                    # enum radio | tv
├── application/stream_mode_notifier.dart      # cambio Radio<->TV con orden garantizado
└── presentation/stream_section.dart           # selector RADIO / TV
```
Modificados: `main.dart` (inicia el servicio de audio y la radio),
`main_screen.dart`, `live_active_slot.dart`, `app_bottom_navigation.dart`,
`app_constants.dart`, `pubspec.yaml`.

### URL de la radio

Ver la sección siguiente: las URLs las configura el administrador en
Firestore. `AppConstants.radioStreamUrl` quedó solo como **respaldo**.

### Dependencias

`just_audio` y `audio_service` (nada más). Se eligió `audio_service` y no
`just_audio_background` porque este último no tiene botón de *Detener* en
la notificación.

### ⚠️ Configuración Android (en tu carpeta `android/` real) — obligatoria

Sin esto la radio no puede arrancar. Si falta, la app **no se rompe**: la
radio muestra "No se pudo conectar" y el error queda en el log
(`No se pudo iniciar el servicio de audio de la radio`).

**1. `android/app/src/main/AndroidManifest.xml`**

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">   <!-- agregar xmlns:tools si no está -->

    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

    <application
        ...lo que ya tenés...
        android:usesCleartextTraffic="true">      <!-- el stream es http:// -->

        <!-- audio_service -->
        <service
            android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService" />
            </intent-filter>
        </service>

        <receiver
            android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON" />
            </intent-filter>
        </receiver>
    </application>
</manifest>
```
- `usesCleartextTraffic`: el stream es `http://` y Android bloquea HTTP por
  defecto. Si ya lo tenías (dijiste que probaste el stream), no lo
  repitas. Es global para la app; si preferís limitarlo a un dominio,
  usá un `network_security_config`.
- Los permisos `INTERNET` y `POST_NOTIFICATIONS` pueden ya estar.

**2. `MainActivity`** — debe extender `AudioServiceActivity`
(`android/app/src/main/kotlin/com/example/iglesia_app/MainActivity.kt`):

```kotlin
package com.example.iglesia_app

import com.ryanheise.audioservice.AudioServiceActivity

class MainActivity : AudioServiceActivity()
```

**3. Ícono de la notificación**: copiar a tu `android/app/src/main/res/` las
carpetas `drawable-*` con `ic_stat_notify.png` (la cruz blanca; vienen en
este zip, ya las habías copiado para las notificaciones push). La
notificación de la radio usa `drawable/ic_stat_notify`
(`AppConstants.radioNotificationIcon`); si el archivo no existe,
Android no puede crearla. Alternativa temporal: poner en esa constante
`'mipmap/ic_launcher'`.

**4. Builds release**: copiar `android/app/src/main/res/raw/keep.xml`
(viene en este zip). Evita que el optimizador de recursos borre los
íconos de la notificación, que se resuelven por nombre en tiempo de
ejecución.

### Cómo probar

1. **Radio automática**: cerrar la app por completo y abrirla → aparece
   "Conectando..." y luego "EN VIVO" con audio, sin tocar Play. Sin barra
   de duración.
2. **YouTube no se carga**: en ese estado, el consumo de datos es solo
   audio (Ajustes → Uso de datos). Selector en RADIO.
3. **Controles**: Pausar → silencio y "En pausa". Reproducir → vuelve al
   "ahora" del stream. Detener → silencio, "Detenida", y desaparece la
   notificación.
4. **Segundo plano**: con la radio sonando, (a) ir al Home del teléfono,
   (b) abrir otra app, (c) bloquear la pantalla → sigue sonando y la
   notificación multimedia tiene Pausar/Detener que funcionan (también
   desde la pantalla de bloqueo).
5. **Radio → TV**: con la radio sonando tocar **TV** → la radio se
   detiene, desaparece la notificación, y recién ahí carga YouTube (si hay
   un Live activo). No debe quedar audio de radio debajo del video.
6. **TV → Radio**: tocar **RADIO** → YouTube se descarta y la radio
   arranca sola.
7. **Exclusividad**: en modo TV, con un auricular Bluetooth probar el
   botón play/pausa → no debe encender la radio.
8. **Fullscreen de YouTube** (modo TV): ver sección siguiente.
9. **Privacidad**: Configuración → Privacidad.

> Nota: este código se revisó a mano pero **no se pudo compilar ni
> ejecutar** donde se escribió (no hay SDK de Flutter). Correr
> `flutter clean && flutter pub get && flutter run` y revisar el log.
> El stream depende de listen2myradio (hosting de terceros): si el
> servicio cae, la radio muestra "No se pudo conectar".

## Radio: varias URLs desde el panel, failover y barra de reproducción

### 1. URLs editables desde el administrador

- **Panel → Radio** (`AdminRadioSettingsPage`, ruta `/admin/panel/radio`,
  protegida por `AdminGuard`). Un solo campo, URLs separadas por comas, en
  orden de prioridad:
  `https://servidor1.com/stream, https://servidor2.com/stream`.
  Muestra el orden de prueba, descarta las no válidas (solo `http`/`https`)
  y guarda el texto normalizado (sin repetidas). Una URL no puede contener
  comas.
- Se guarda en Firestore: `settings/radio` →
  `{ streamUrls: "url1, url2", updatedAt, updatedBy }`.
- **Reglas** (`firestore.rules`): lectura pública (la app no inicia
  sesión), escritura solo con `isAdmin()` y `streamUrls` tiene que ser
  texto de hasta 2000 caracteres. **Hay que desplegarlas**:
  ```bash
  firebase deploy --only firestore:rules
  ```
  (no requiere plan Blaze). Sin esto el panel no podrá guardar.
- **Respaldo**: si el documento no existe, no tiene URLs válidas o
  Firestore no responde en 3 s, la radio usa
  `AppConstants.radioStreamUrl`. Nunca queda esperando a Firestore.
- **Cuándo se aplican los cambios**: en la *próxima conexión* de la radio
  (al abrir la app, al reanudar tras una pausa, o tras un corte). No
  interrumpen a quien ya está escuchando. No hace falta publicar una
  versión nueva.

### 2. Cambio automático de servidor (failover)

Lo hace `RadioAudioHandler`. Una **ronda** prueba cada URL **una sola vez**:

| Situación | Dónde empieza la ronda |
|---|---|
| Abrir la app / tocar Reproducir / reanudar | En la primera URL (la prioritaria) |
| Corte en pleno uso (error, el servidor cierra, o 20 s sin datos) | En la siguiente a la que falló; da la vuelta y deja para el final la que acaba de fallar |

- Una URL que no responde en 10 s cuenta como fallo y se pasa a la siguiente.
- Si ninguna conecta: se detiene, muestra *"No se pudo conectar con
  ninguno de los N servidores..."* y el botón pasa a **Reintentar**.
- **Sin ciclos infinitos**: cada URL se prueba como máximo una vez por
  ronda, y los cortes en pleno uso se recuperan solos como máximo **3
  veces en 2 minutos**; si se supera, se detiene con un mensaje en vez de
  saltar entre servidores sin fin. Una nueva orden manual reinicia el
  conteo.
- Entre dos intentos **no se detiene el reproductor** (si no, Android
  cerraría el servicio en primer plano y, con la pantalla bloqueada, no
  podría volver a iniciarlo en Android 12+): durante la ronda se informa
  "cargando". Por eso el cambio de servidor funciona también en segundo
  plano.
- En pantalla: *"Conectando (servidor 2 de 3)..."* mientras prueba, y
  *"Servidor alternativo 2 de 3"* si está sonando uno que no es el
  principal.

### 3. Barra de reproducción — y por qué NO hay retroceder en vivo

Qué se agregó (`radio_player_view.dart`): Reproducir/Pausar, Detener,
estado de conexión/reproducción, y el **tiempo que se lleva escuchando**
(solo suma lo que realmente sonó; no cuenta pausas ni cortes).

**Retroceder/adelantar y barra de progreso: solo si el audio lo permite.**
La app lo decide en tiempo de ejecución: si el reproductor informa una
*duración conocida* (audio grabado) aparecen la barra real y los botones
−10 s / +10 s; si no (una transmisión en directo), **no se muestran**,
porque no hay duración ni posición real que mostrar.

Lo que se verificó sobre tu servidor:
- Una radio en directo Shoutcast/Icecast es un flujo continuo: no tiene
  `Content-Length`, no admite pedir rangos y el servidor no conserva lo que
  ya emitió. **No hay seek ni "volver unos minutos".**
- Revisé la información pública de Listen2MyRadio: ofrece Shoutcast e
  Icecast; el plan gratuito es "solo transmisión en vivo" (AutoDJ, que
  podría grabar o programar, figura como parte de los planes pagos — esa
  página puede estar desactualizada).
- **No pude consultar tu servidor** desde donde trabajo (sin acceso a
  internet), así que comprobalo vos con estos comandos:
  ```bash
  # cabeceras del stream (5 s)
  curl -s -D - -o /dev/null -m 5 -H "Icy-MetaData: 1" http://uk4freenew.listen2myradio.com:17220/stream
  # ¿acepta pedir un rango? (206 = sí; 200 = ignora el rango)
  curl -s -D - -o /dev/null -m 5 -r 0-1023 http://uk4freenew.listen2myradio.com:17220/stream
  ```
  Esperable en un stream en vivo: `Content-Type: audio/mpeg` (o `aacp`),
  cabeceras `icy-*`, **sin** `Content-Length`, y código `200` en la
  segunda prueba.

**Alternativas viables para "volver atrás" (no implementadas):**
1. **Grabaciones**: publicar los programas ya emitidos como archivos MP3
   en un hosting con soporte de rangos HTTP. Con la lógica actual, si una
   de las URLs configuradas apunta a un archivo así, la barra y los botones
   ±10 s aparecen solos. Requiere tener esos archivos y dónde alojarlos
   (si pensás en Firebase Storage, verificá si te exige plan Blaze).
2. **Búfer local limitado (time-shift)**: la app guardaría los últimos N
   minutos del stream y dejaría retroceder dentro de ellos. `just_audio`
   permite fuentes propias (`StreamAudioSource`), pero hay que escribir la
   captura y el buffer: más memoria o disco, más consumo de batería y de
   datos, y más complejidad en teléfonos de pocos recursos. Solo conviene
   si de verdad lo necesitan.

### Archivos de esta mejora

Nuevos: `radio/domain/radio_settings.dart`, `radio/domain/radio_state.dart`,
`radio/data/radio_settings_repository.dart`,
`admin/presentation/admin_radio_settings_page.dart`.
Modificados: `radio_audio_handler.dart`, `radio_controller.dart`,
`radio_providers.dart`, `radio_player_view.dart`, `admin_panel_page.dart`,
`app_router.dart`, `app_routes.dart`, `firestore.rules`,
`app_constants.dart`. No cambian: `StreamModeNotifier`, `MainScreen`,
`main.dart`, ni la configuración de segundo plano.

### Cómo probar

```bash
flutter clean && flutter pub get && flutter run
firebase deploy --only firestore:rules
```
1. **Panel**: Configuración → Administración → Radio. Pegar
   `http://127.0.0.1:9/stream, http://uk4freenew.listen2myradio.com:17220/stream`
   (la primera es inválida a propósito) → Guardar.
2. **Failover al abrir**: cerrar la app y abrirla → "Conectando (servidor 1
   de 2)...", luego pasa al 2 y suena, con "Servidor alternativo 2 de 2".
3. **Ninguna funciona**: dejar solo URLs inválidas → mensaje claro y botón
   **Reintentar**; no debe quedar reintentando solo.
4. **Cambios en vivo**: poner la URL buena primero → pausar y reproducir
   (o reabrir la app): usa la nueva configuración sin reinstalar.
5. **Corte en pleno uso**: con la radio sonando y 2 URLs buenas, cortar el
   internet unos segundos → intenta reconectar; si se cortan más de 3 veces
   en 2 minutos, se detiene con mensaje.
6. **Segundo plano**: bloquear la pantalla con la radio sonando y repetir
   el corte → se recupera sin abrir la app y la notificación se mantiene.
7. **Seguridad**: con una cuenta que no sea admin, un `set` sobre
   `settings/radio` debe dar `permission-denied` (Rules Playground de
   Firebase Console).
8. **Barra**: en vivo se ve "Escuchando hace mm:ss", sin barra ni ±10 s.
   Para ver la barra real, poner una URL de un MP3 de prueba: aparece la
   barra y los botones −10/+10.

> Revisado a mano, **no compilado ni ejecutado** (no hay SDK de Flutter
> donde se escribió). Quedan sin comprobar en un dispositivo: el
> comportamiento real de ExoPlayer ante cortes (que el estado de la
> notificación se mantenga entre intentos) y los tiempos de espera
> elegidos (10 s de conexión, 20 s sin datos): ajustables en las
> constantes de `RadioAudioHandler`.

## Fullscreen de YouTube: vuelta al comportamiento normal

Se **revirtieron** las últimas modificaciones de pantalla completa, que
habían vuelto lento el reproductor. Se eliminó:

- la pantalla completa propia (`_manualFullScreen`, `_ManualFullScreenPlayer`,
  `immersiveSticky` y `setPreferredOrientations` a landscape manuales);
- el giro visual con `Transform.rotate` ("Ver en horizontal") — un
  `Transform` sobre un WebView obliga a Flutter a usar un modo de
  renderizado mucho más lento;
- el segundo botón "Pantalla Completa", los botones de play/pause y el
  modo solo-audio (este último queda reemplazado por la **Radio**, que
  ahorra muchos más datos: no baja video).

Queda exactamente el esquema que ya habías confirmado como correcto:
`YoutubePlayerBuilder` envolviendo el `Scaffold` completo, el botón de
pantalla completa del propio reproductor, y `onExitFullScreen`. Ese
callback corre **una sola vez, al salir** de pantalla completa (restaura
las barras del sistema y permite rotar de nuevo); no hay listeners,
timers ni lógica de orientación ejecutándose durante la reproducción.

**Navegación**: la barra inferior es `Inicio | Redes | Configuración`.
**Privacidad** se abre desde Configuración → Privacidad (la misma
pantalla de siempre, ruta `/privacy`).

## Ícono de la app y de las notificaciones (a partir del logo real)

Se generaron 2 cosas distintas a partir del logo que compartiste
(`HOSPITAL SOBRENATURAL`):

### 1. Ícono de la app (launcher)

- `assets/icon/icon.png` — tu logo completo, a color, 1024×1024.
- `pubspec.yaml` — se agregó `flutter_launcher_icons` (dev dependency)
  con la configuración apuntando a ese archivo.

**Para generarlo en tu proyecto:**
```bash
flutter pub get
dart run flutter_launcher_icons
```
Esto reemplaza el ícono de Flutter por defecto en todas las densidades
de Android automáticamente — no hace falta tocar nada más a mano.

### 2. Ícono de las notificaciones (silueta blanca simple)

Se intentó extraer una silueta automáticamente del logo real, pero al
tener tanto detalle (fuego, vidrio, banderas, texturas) el resultado
era una mancha blanca irreconocible — no tenía sentido entregarlo así.
En su lugar, se generó una **cruz blanca simple** (el símbolo cristiano
más reconocible y el que mejor funciona a tamaños chicos), ya en los
tamaños exactos que pide Android:

```
android/app/src/main/res/drawable-mdpi/ic_stat_notify.png    (24x24)
android/app/src/main/res/drawable-hdpi/ic_stat_notify.png    (36x36)
android/app/src/main/res/drawable-xhdpi/ic_stat_notify.png   (48x48)
android/app/src/main/res/drawable-xxhdpi/ic_stat_notify.png  (72x72)
android/app/src/main/res/drawable-xxxhdpi/ic_stat_notify.png (96x96)
```

**Para activarlo**: copiar esas 5 carpetas `drawable-*` (con su archivo
adentro) a tu `android/app/src/main/res/` real, fusionando con lo que
ya tengas ahí (no deberían pisar nada existente, son carpetas nuevas).
Después, en `android/app/src/main/AndroidManifest.xml`, agregar —junto
al `meta-data` del canal que ya pusimos— este otro:
```xml
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/ic_stat_notify" />
```

Si más adelante conseguís una versión simplificada de tu logo (un
"isotipo" de un solo trazo, sin degradados ni texturas), avisame y
reemplazamos esta cruz genérica por una silueta real de tu marca — el
proceso es el mismo, solo cambia el archivo de origen.

### Cómo probar

1. Correr `dart run flutter_launcher_icons` y confirmar que el ícono de
   la app cambió (desinstalar/reinstalar para verlo reflejado).
2. Copiar los `drawable-*` y agregar el `meta-data` del ícono de
   notificación.
3. Desinstalar/reinstalar la app de nuevo (los recursos nativos no se
   actualizan con un simple `flutter run` encima de una instalación
   existente).
4. Enviar una notificación de prueba: debería verse la cruz blanca en
   la barra de estado y en el heads-up, en vez del ícono de Flutter.

Antes, con la app abierta, una notificación no mostraba nada visual
(solo un log). Ahora `FcmService` muestra un `SnackBar` temporal
superpuesto sobre la pantalla actual, sin navegar solo ni interrumpir
lo que el usuario está viendo. Al tocarlo, ejecuta la misma acción que
tocar la notificación del sistema (hoy, ir a Home).

### Cómo funciona

- `main.dart` define `rootScaffoldMessengerKey`, anclado en
  `MaterialApp.router` (`scaffoldMessengerKey: ...`). Esto permite
  mostrar el SnackBar desde `FcmService` sin necesitar el
  `BuildContext` de una pantalla en particular — una notificación
  puede llegar estando en cualquier pestaña.
- `FcmService` ahora recibe ese key en el constructor:
  `FcmService(container, rootScaffoldMessengerKey)`.
- `_handleForegroundMessage` arma el `SnackBar` (título en negrita +
  cuerpo) envuelto en un `InkWell`: tocarlo llama a
  `_handleNotificationTap`, la misma lógica que ya se usaba para
  cuando la app está en segundo plano o cerrada.

### Para activarlo

Al descomentar el bloque de Firebase + FCM en `main.dart` (junto con
todo lo demás, ver "Configurar Firebase"), la línea queda:
```dart
await FcmService(container, rootScaffoldMessengerKey).initialize();
```

### Cómo probar

1. Con la app abierta en cualquier pestaña, enviar una notificación de
   prueba (desde Firebase Console o el panel administrativo).
2. Debe aparecer un SnackBar con título y mensaje, sin cambiar de
   pantalla ni interrumpir lo que se estaba viendo.
3. Tocarlo debe navegar a Home. Dejarlo sin tocar: debe desaparecer
   solo a los 5 segundos, sin efecto secundario.
4. Confirmar que sigue funcionando igual que antes con la app en
   segundo plano y cerrada (eso lo muestra el sistema operativo, no
   cambió nada ahí).

## Proximos pasos posibles (no pedidos todavia)
- Restringir el schedule de la Cloud Function a horarios especificos si
  se necesita revisar mas seguido sin pasarse de cuota.
