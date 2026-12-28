import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../data/models.dart';

typedef TargetResolver = Future<StreamTarget> Function();

class PlaybackController extends ChangeNotifier {
  PlaybackController(
    this._resolver, {
    this.live = false,
    this.renewAfter = const Duration(minutes: 30),
  });

  final TargetResolver _resolver;
  final bool live;
  final Duration renewAfter;

  static const baseHeaders = {
    'Referer': 'https://huhu.bz/',
    'Origin': 'https://huhu.bz',
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36',
  };

  Player? _player;
  VideoController? _video;
  StreamSubscription<String>? _errorSub;
  Timer? _timer;
  bool _renewing = false;
  bool _useFallback = false;
  bool _disposed = false;

  bool loading = true;
  String? error;

  Player? get player => _player;
  VideoController? get video => _video;

  Future<void> start() async {
    loading = true;
    error = null;
    _useFallback = false;
    _notify();
    try {
      final target = await _resolver();
      _player ??= Player();
      _video ??= VideoController(_player!);
      _errorSub ??= _player!.stream.error.listen((_) => _onStreamError());
      await _open(target);
      loading = false;
    } catch (e) {
      error = '$e';
      loading = false;
    }
    _notify();
    if (live) _schedule();
  }

  Future<void> renew() async {
    if (_renewing || _disposed) return;
    _renewing = true;
    _timer?.cancel();
    try {
      final target = await _resolver();
      await _open(target);
      error = null;
    } catch (e) {
      error = '$e';
    }
    _renewing = false;
    _notify();
    if (live) _schedule();
  }

  Future<void> _open(StreamTarget target) async {
    final url = _useFallback ? (target.fallbackUrl ?? target.url) : target.url;
    await _player!.open(
      Media(
        url,
        httpHeaders: {...baseHeaders, ...target.headers},
      ),
    );
  }

  void _onStreamError() {
    if (_disposed) return;
    if (live) {
      _useFallback = true;
      unawaited(renew());
    } else {
      error = 'Le flux a été interrompu.';
      _notify();
    }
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
    _player?.dispose();
    super.dispose();
  }
}
