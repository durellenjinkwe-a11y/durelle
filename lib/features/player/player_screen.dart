import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../playback/stream_controller.dart';
import '../../ui/theme.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.title,
    required this.resolver,
    this.subtitle,
    this.live = false,
    this.onPickSource,
  });

  final String title;
  final String? subtitle;
  final TargetResolver resolver;
  final bool live;
  final Future<TargetResolver?> Function()? onPickSource;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final PlaybackController _playback;

  @override
  void initState() {
    super.initState();
    _playback = PlaybackController(widget.resolver, live: widget.live);
    _playback.start();
  }

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: _playback,
        builder: (context, _) {
          if (_playback.loading && _playback.video == null) {
            return _LoadingView(title: widget.title, status: _playback.status);
          }
          if (_playback.error != null && _playback.video == null) {
            return _ErrorView(
              message: _playback.error!,
              onRetry: _playback.start,
            );
          }
          final data = _controlsData(context);
          return Stack(
            children: [
              Positioned.fill(
                child: _playback.video == null
                    ? const SizedBox.shrink()
                    : MaterialVideoControlsTheme(
                        normal: data,
                        fullscreen: data,
                        child: Video(controller: _playback.video!),
                      ),
              ),
              if (_playback.error != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24,
                  child: Center(
                    child: _ErrorBanner(message: _playback.error!),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  MaterialVideoControlsThemeData _controlsData(BuildContext context) {
    return MaterialVideoControlsThemeData(
      visibleOnMount: true,
      seekBarPositionColor: durelleAccent,
      seekBarThumbColor: durelleAccent,
      buttonBarButtonColor: durelleCream,
      topButtonBarMargin: const EdgeInsets.symmetric(horizontal: 8),
      topButtonBar: [
        IconButton(
          tooltip: 'Retour',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (widget.subtitle != null)
                Text(
                  widget.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
            ],
          ),
        ),
        if (widget.live) const _LiveBadge(),
        if (widget.onPickSource != null)
          IconButton(
            tooltip: 'Changer de source',
            icon: const Icon(Icons.list_alt),
            onPressed: () async {
              final next = await widget.onPickSource?.call();
              if (next != null && mounted) {
                _playback.setResolver(next);
                await _playback.renew();
              }
            },
          ),
        IconButton(
          tooltip: widget.live ? 'Rafraîchir le flux' : 'Relancer la source',
          icon: const Icon(Icons.refresh),
          onPressed: _playback.renew,
        ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: durelleAccent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        'EN DIRECT',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: Color(0xFF1B120C),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.title, required this.status});

  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(status, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              'Lecture impossible',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => onRetry(),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
