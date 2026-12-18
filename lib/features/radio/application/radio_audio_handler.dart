import 'dart:async';
import 'dart:developer' as developer;

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/radio_state.dart';
import '../domain/radio_status.dart';

/// Lo que el usuario (o el sistema, via la notificacion o los botones
/// del auricular) pidio que haga la radio. Es distinto del estado real
/// del reproductor: la intencion puede ser "sonar" mientras el
/// reproductor todavia esta conectando.
enum _Intent { stopped, paused, playing }

/// Reproductor de la radio, con soporte de segundo plano y varios
/// servidores.
///
/// Envuelve un `AudioPlayer` de `just_audio` y lo expone a Android como
/// reproduccion multimedia mediante `audio_service`: servicio en primer
/// plano + notificacion con Pausar/Reanudar y Detener.
///
/// ## Varias URLs (failover)
/// La lista la entrega `urlResolver` en CADA conexion (asi se aplican los
/// cambios que haga el administrador en Firestore). Una "ronda" prueba
/// cada URL UNA sola vez, en orden:
/// - inicio o reanudacion manual: empieza por la primera (la prioritaria);
/// - corte en pleno uso: empieza por la siguiente a la que fallo y da la
///   vuelta, dejando para el final la que acaba de fallar.
/// Si ninguna conecta, se muestra un error y el usuario puede reintentar.
///
/// ## Sin ciclos infinitos
/// - cada URL se prueba como maximo una vez por ronda;
/// - una conexion que no responde en [_connectTimeout] cuenta como fallo;
/// - los cortes en pleno uso se recuperan solos como maximo
///   [_maxRecoveries] veces dentro de [_recoveryWindow]; si se supera, se
///   detiene con un mensaje en vez de saltar entre servidores sin fin.
///
/// ## En vivo vs. grabado
/// Una radio en directo no tiene duracion, asi que no hay barra de
/// progreso ni se puede retroceder. Solo si el contenido tiene duracion
/// (`just_audio` la informa) se habilita el seek.
class RadioAudioHandler extends BaseAudioHandler {
  RadioAudioHandler() {
    _player.playbackEventStream.listen(
      (_) => playbackState.add(_buildPlaybackState()),
      onError: _onPlayerError,
    );
    _player.playerStateStream.listen(_onPlayerState);
  }

  // Limites (ver la explicacion de arriba).
  static const Duration _connectTimeout = Duration(seconds: 10);
  static const Duration _stallTimeout = Duration(seconds: 20);
  static const Duration _recoveryWindow = Duration(minutes: 2);
  static const int _maxRecoveries = 3;

  final AudioPlayer _player = AudioPlayer();

  /// Lo asigna `RadioController`. Devuelve la lista de URLs vigente.
  Future<List<String>> Function()? urlResolver;

  /// Garantia de exclusividad Radio/TV. Mientras esta en `false` (modo
  /// TV), ninguna orden de reproduccion arranca la radio: ni la UI, ni
  /// la notificacion, ni el boton de un auricular Bluetooth.
  bool playbackAllowed = true;

  String _title = '';
  List<String> _urls = const [];
  int _activeIndex = -1; // servidor que esta sonando
  int _attemptServer = 0; // servidor que se esta probando (1-based)

  _Intent _intent = _Intent.stopped;
  bool _connecting = false; // hay una ronda de conexion en curso
  bool _hasError = false;
  String? _errorMessage;
  bool _canSeek = false;

  /// Se incrementa con cada orden que cancela lo anterior (parar, pausar,
  /// nueva ronda): las rondas viejas lo comparan y se abandonan solas.
  int _session = 0;

  final List<DateTime> _recoveries = [];
  Timer? _stallTimer;

  /// Tiempo realmente escuchado en vivo (no cuenta pausas ni cortes).
  final Stopwatch _listenWatch = Stopwatch();

  RadioState _state = RadioState.stopped;
  final StreamController<RadioState> _stateController =
      StreamController<RadioState>.broadcast();

  RadioState get state => _state;
  Stream<RadioState> get stateStream => _stateController.stream;

  /// En vivo: tiempo escuchando. Grabado: posicion real del audio.
  RadioPosition get currentPosition => RadioPosition(
        position: _canSeek ? _player.position : _listenWatch.elapsed,
        duration: _canSeek ? _player.duration : null,
      );

  // ---------------------------------------------------------------------
  // Ordenes
  // ---------------------------------------------------------------------

  /// Punto de entrada desde la app: fija el titulo y reproduce.
  Future<void> startStream({required String title}) async {
    if (!playbackAllowed) return;
    _title = title;
    if (mediaItem.value?.title != title) _publishMediaItem();
    await play();
  }

  @override
  Future<void> play() async {
    if (!playbackAllowed || _title.isEmpty) return;
    if (_intent == _Intent.playing && !_hasError) return; // ya conectando o sonando

    _intent = _Intent.playing;
    _hasError = false;
    _errorMessage = null;
    _recoveries.clear(); // inicio manual: presupuesto de recuperaciones nuevo
    final session = ++_session;
    _connecting = true;
    _attemptServer = 0;
    _emit();

    final urls = await _loadUrls();
    if (session != _session) return; // mientras tanto se pauso o detuvo
    if (urls.isEmpty) {
      await _failAll('No hay ninguna URL de radio configurada.');
      return;
    }
    _urls = urls;
    await _connectRound(session: session, startIndex: 0);
  }

  @override
  Future<void> pause() async {
    if (_intent != _Intent.playing) return;
    _session++; // cancela cualquier ronda de conexion en curso
    _intent = _Intent.paused;
    _connecting = false;
    _stopStallTimer();
    _listenWatch.stop();
    _emit();
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    _session++;
    _intent = _Intent.stopped;
    _connecting = false;
    _hasError = false;
    _errorMessage = null;
    _canSeek = false;
    _activeIndex = -1;
    _stopStallTimer();
    _listenWatch
      ..stop()
      ..reset();
    _emit();
    await _player.stop();
    // Espera a que audio_service reciba el estado "idle": cuando esto
    // termina, el servicio en primer plano y la notificacion ya se
    // quitaron. Cambiar a TV depende de esto (la radio tiene que estar
    // realmente apagada antes de cargar YouTube). El timeout evita que
    // la UI quede colgada si por algun motivo no llega ese estado.
    await playbackState
        .firstWhere((s) => s.processingState == AudioProcessingState.idle)
        .timeout(
          const Duration(seconds: 2),
          onTimeout: () => playbackState.value,
        );
  }

  /// Solo con audio grabado. En vivo se ignora.
  @override
  Future<void> seek(Duration position) async {
    if (!_canSeek) return;
    await _player.seek(position);
  }

  Future<void> seekBy(Duration delta) async {
    final duration = _player.duration;
    if (!_canSeek || duration == null) return;
    var target = _player.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (target > duration) target = duration;
    await _player.seek(target);
  }

  // ---------------------------------------------------------------------
  // Conexion y failover
  // ---------------------------------------------------------------------

  Future<List<String>> _loadUrls() async {
    try {
      final resolver = urlResolver;
      if (resolver != null) return await resolver();
    } catch (error, stackTrace) {
      developer.log(
        'No se pudo obtener la lista de URLs',
        name: 'RadioAudioHandler',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return const [];
  }

  /// Prueba cada URL UNA vez, empezando por `startIndex` y dando la vuelta.
  ///
  /// IMPORTANTE: entre un intento y el siguiente NO se llama a
  /// `_player.stop()`. Si se hiciera, audio_service veria el estado "idle"
  /// y cerraria el servicio en primer plano; en Android 12+ no se puede
  /// volver a iniciar uno desde segundo plano, asi que un corte con la
  /// pantalla bloqueada ya no se podria recuperar. `setAudioSource`
  /// reemplaza la fuente anterior por si solo, y mientras dura la ronda
  /// `_buildPlaybackState` informa "cargando" (no "idle").
  Future<void> _connectRound({
    required int session,
    required int startIndex,
  }) async {
    final count = _urls.length;

    for (var attempt = 0; attempt < count; attempt++) {
      if (session != _session) return;

      final index = (startIndex + attempt) % count;
      _attemptServer = index + 1;
      _emit();

      try {
        await _player
            .setAudioSource(AudioSource.uri(Uri.parse(_urls[index])))
            .timeout(_connectTimeout);
        if (session != _session) return;

        _activeIndex = index;
        _connecting = false;
        _canSeek = _hasKnownDuration(_player.duration);
        _publishMediaItem();
        _listenWatch.start();
        _emit();
        // Sin await a proposito: el Future de `play()` en just_audio solo
        // se completa cuando la reproduccion termina o se pausa.
        unawaited(_player.play());
        return;
      } on PlayerInterruptedException {
        return; // otra orden (parar, pausar, otra ronda) interrumpio la carga
      } catch (error, stackTrace) {
        developer.log(
          'El servidor ${index + 1} de $count no respondio',
          name: 'RadioAudioHandler',
          error: error,
          stackTrace: stackTrace,
        );
        // Se sigue con la proxima URL de la ronda.
      }
    }

    if (session != _session) return;
    await _failAll(
      count == 1
          ? 'No se pudo conectar con la radio. Revisá tu conexión y tocá '
              'Reproducir para reintentar.'
          : 'No se pudo conectar con ninguno de los $count servidores. '
              'Revisá tu conexión y tocá Reproducir para reintentar.',
    );
  }

  /// Corte de la transmision EN PLENO USO (error, el servidor cerro la
  /// conexion, o se quedo sin datos demasiado tiempo).
  Future<void> _onStreamFailure(String reason) async {
    if (_intent != _Intent.playing || _connecting) return;
    developer.log(
      'Corte de la transmision: $reason',
      name: 'RadioAudioHandler',
    );

    final now = DateTime.now();
    _recoveries.removeWhere((t) => now.difference(t) > _recoveryWindow);
    if (_recoveries.length >= _maxRecoveries) {
      await _failAll(
        'La transmisión se cortó varias veces seguidas. Tocá Reproducir '
        'para reintentar.',
      );
      return;
    }
    _recoveries.add(now);

    final session = ++_session;
    _connecting = true;
    _stopStallTimer();
    _listenWatch.stop();
    _emit();

    // Se vuelve a consultar la lista: si el administrador la cambio, se usa
    // la nueva (desde la primera). Si es la misma, se sigue con el servidor
    // siguiente al que fallo.
    final fresh = await _loadUrls();
    if (session != _session) return;
    if (fresh.isEmpty) {
      await _failAll('No hay ninguna URL de radio configurada.');
      return;
    }
    final sameConfig = _sameList(fresh, _urls);
    final startIndex =
        (sameConfig && fresh.length > 1) ? (_activeIndex + 1) % fresh.length : 0;
    _urls = fresh;
    await _connectRound(session: session, startIndex: startIndex);
  }

  /// Ninguna URL funciono (o se agotaron las recuperaciones automaticas).
  Future<void> _failAll(String message) async {
    _session++;
    _intent = _Intent.stopped;
    _connecting = false;
    _hasError = true;
    _errorMessage = message;
    _canSeek = false;
    _activeIndex = -1;
    _stopStallTimer();
    _listenWatch
      ..stop()
      ..reset();
    _emit();
    try {
      await _player.stop();
    } catch (_) {
      // Ya estaba caido: nada mas que hacer.
    }
  }

  // ---------------------------------------------------------------------
  // Eventos del reproductor
  // ---------------------------------------------------------------------

  void _onPlayerState(PlayerState state) {
    // Durante una ronda de conexion, los fallos los maneja la propia ronda.
    if (_connecting) {
      _emit();
      return;
    }

    if (_intent == _Intent.playing) {
      switch (state.processingState) {
        case ProcessingState.completed:
          if (_canSeek) {
            // Audio grabado que llego al final: es normal, no un corte.
            unawaited(stop());
          } else {
            unawaited(_onStreamFailure('el servidor cerró la transmisión'));
          }
          return;
        case ProcessingState.buffering:
        case ProcessingState.loading:
          _startStallTimer(); // sin datos: si dura demasiado, se trata como corte
        case ProcessingState.ready:
          _stopStallTimer();
        case ProcessingState.idle:
          break;
      }
    } else {
      _stopStallTimer();
    }

    // Interrupciones del sistema (llamada, otra app con audio): just_audio
    // pausa y reanuda solo. Se refleja en la intencion para que la UI
    // muestre "En pausa" en vez de quedarse en "Conectando...".
    if (state.processingState == ProcessingState.ready) {
      if (_intent == _Intent.playing && !state.playing) {
        _intent = _Intent.paused;
        _listenWatch.stop();
      } else if (_intent == _Intent.paused && state.playing) {
        _intent = _Intent.playing;
        _listenWatch.start();
      }
    }
    _emit();
  }

  void _onPlayerError(Object error, StackTrace stackTrace) {
    developer.log(
      'Error del reproductor de radio',
      name: 'RadioAudioHandler',
      error: error,
      stackTrace: stackTrace,
    );
    if (_connecting) return; // lo maneja la ronda de conexion
    unawaited(_onStreamFailure('error del reproductor'));
  }

  void _startStallTimer() {
    _stallTimer ??= Timer(_stallTimeout, () {
      _stallTimer = null;
      unawaited(_onStreamFailure('sin datos por ${_stallTimeout.inSeconds} s'));
    });
  }

  void _stopStallTimer() {
    _stallTimer?.cancel();
    _stallTimer = null;
  }

  // ---------------------------------------------------------------------
  // Estado hacia la UI y hacia Android
  // ---------------------------------------------------------------------

  RadioStatus _computeStatus() {
    if (_hasError) return RadioStatus.error;
    switch (_intent) {
      case _Intent.stopped:
        return RadioStatus.stopped;
      case _Intent.paused:
        return RadioStatus.paused;
      case _Intent.playing:
        if (_connecting) return RadioStatus.connecting;
        final ready = _player.processingState == ProcessingState.ready;
        return (ready && _player.playing)
            ? RadioStatus.playing
            : RadioStatus.connecting;
    }
  }

  void _emit() {
    playbackState.add(_buildPlaybackState());

    final next = RadioState(
      status: _computeStatus(),
      serverNumber:
          _connecting ? _attemptServer : (_activeIndex >= 0 ? _activeIndex + 1 : 0),
      serverCount: _urls.length,
      canSeek: _canSeek,
      message: _hasError ? _errorMessage : null,
    );
    if (next == _state) return;
    _state = next;
    _stateController.add(next);
  }

  void _publishMediaItem() {
    mediaItem.add(
      MediaItem(
        id: 'radio-en-vivo',
        title: _title,
        artist: _canSeek ? null : 'EN VIVO',
        // Sin duracion en vivo: asi la notificacion no muestra una barra
        // de progreso que no significaria nada.
        duration: _canSeek ? _player.duration : null,
      ),
    );
  }

  /// Estado que se le informa a Android (notificacion multimedia). Usa la
  /// INTENCION y si hay una conexion en curso, no solo el estado crudo del
  /// reproductor: asi, entre dos intentos de conexion, Android ve
  /// "cargando" y mantiene vivo el servicio en primer plano.
  PlaybackState _buildPlaybackState() {
    final playing = _intent == _Intent.playing;
    return PlaybackState(
      controls: [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: _canSeek
          ? const <MediaAction>{MediaAction.seek}
          : const <MediaAction>{},
      androidCompactActionIndices: const [0, 1],
      processingState: _connecting
          ? AudioProcessingState.loading
          : _mapProcessingState(_player.processingState),
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    );
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }

  bool _hasKnownDuration(Duration? duration) =>
      duration != null && duration > Duration.zero;

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
