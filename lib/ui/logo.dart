import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ChannelLogo extends StatelessWidget {
  const ChannelLogo({super.key, required this.url, this.width = 56, this.height = 32});

  final String? url;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox(
      width: width,
      height: height,
      child: const Icon(Icons.tv, size: 24),
    );
    if (url == null || url!.isEmpty) return fallback;
    return SizedBox(
      width: width,
      height: height,
      child: CachedNetworkImage(
        imageUrl: url!,
        fit: BoxFit.contain,
        placeholder: (_, _) => const Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (_, _, _) => const Icon(Icons.tv, size: 24),
      ),
    );
  }
}
