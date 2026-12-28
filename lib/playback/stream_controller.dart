import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../data/models.dart';
import '../ui/errors.dart';

typedef TargetResolver = Future<StreamTarget> Function();

class PlaybackController extends ChangeNotifier {
  PlaybackController(
    TargetResolver resolver, {
    this.live = false,
    this.renewAfter = const Duration(minutes: 30),
  }) : _resolver = resolver;

  TargetResolver _resolver;
  final bool live;
  final Duration renewAfter;

  static const _defaultUserAgent =
      'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';

  Player? _player;
  VideoController? _video;
  StreamSubscription<String>? _errorSub;
  StreamSubscription<bool>? _playingSub;
  Timer? _timer;
  StreamTarget? _target;
  bool _renewing = false;
  bool _useFallback = false;
  bool _alternateTried = false;
  int _vodRecoveries = 0;
  DateTime? _lastRetry;
  bool _disposed = false;

  bool loading = true;
  String? error;
  String status = 'Connexion au flux…';

  Player? get player => _player;
  VideoController? get video => _video;

  void setResolver(TargetResolver resolver) {
    _resolver = resolver;
  }

  Future<void> start() async {
    loading = true;
    error = null;
    _useFallback = false;
    _alternateTried = false;
    _vodRecoveries = 0;
    _notify();
    try {
      final target = await _resolver();
      _target = target;
      _preparePlayer();
      await _open(target);
      loading = false;
    } catch (e) {
      error = friendlyError(e);
      loading = false;
    }
    _notify();
    if (live) _schedule();
  }

  Future<void> renew() async {
    if (_renewing || _disposed) return;
    _renewing = true;
    _timer?.cancel();
    loading = loading && _video == null;
    status = 'Connexion au flux…';
    _notify();
    try {
      final target = await _resolver();
      _target = target;
      _useFallback = false;
      _alternateTried = false;
      _vodRecoveries = 0;
      _preparePlayer();
      await _open(target);
      error = null;
    } catch (e) {
      error = friendlyError(e);
    }
    _renewing = false;
    loading = false;
    _notify();
    if (live) _schedule();
  }

  void _preparePlayer() {
    _player ??= Player(
      configuration: const PlayerConfiguration(
        bufferSize: 8 * 1024 * 1024,
      ),
    );
    _video ??= VideoController(_player!);
    _errorSub ??= _player!.stream.error.listen((_) => _onStreamError());
    _playingSub ??= _player!.stream.playing.listen((playing) {
      if (playing && !_disposed) {
        error = null;
        loading = false;
        _vodRecoveries = 0;
        _notify();
      }
    });
  }

  Map<String, String> _headersFor(StreamTarget target) {
    final headers = <String, String>{'User-Agent': _defaultUserAgent};
    for (final entry in target.headers.entries) {
      headers.removeWhere((key, _) => key.toLowerCase() == entry.key.toLowerCase());
      headers[entry.key] = entry.value;
    }
    return headers;
  }

  Future<void> _open(StreamTarget target) async {
    final url = _useFallback ? (target.fallbackUrl ?? target.url) : target.url;
    await _player!.open(
      Media(url, httpHeaders: _headersFor(target)),
    );
  }

  Future<void> _openAlternate() async {
    final target = _target;
    if (target == null) return;
    try {
      await _open(target);
      error = null;
    } catch (e) {
      error = friendlyError(e);
    }
    _notify();
  }

  void _onStreamError() {
    if (_disposed) return;
    final target = _target;
    if (!live) {
      if (_vodRecoveries < 2) {
        _vodRecoveries++;
        status = 'Reconnexion à la source…';
        _notify();
        unawaited(renew());
      } else {
        error = 'Le flux a été interrompu. Réessayez ou changez de source.';
        _notify();
      }
      return;
    }
    if (target != null &&
        target.fallbackUrl != null &&
        target.fallbackUrl != target.url &&
        !_alternateTried) {
      _alternateTried = true;
      _useFallback = !_useFallback;
      unawaited(_openAlternate());
      return;
    }
    final now = DateTime.now();
    if (_lastRetry != null &&
        now.difference(_lastRetry!) < const Duration(seconds: 5)) {
      return;
    }
    _lastRetry = now;
    unawaited(renew());
  }

  void _schedule() {
    _timer?.cancel();
    if (_disposed) return;
    _timer = Timer(renewAfter, () => unawaited(renew()));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _errorSub?.cancel();
    _playingSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
