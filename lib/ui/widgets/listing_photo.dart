import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/request_model.dart';
import '../../core/providers.dart';

/// Listing photo with a caller-provided fallback (category icon
/// tile) while loading, when absent, or on error.
class ListingPhoto extends ConsumerWidget {
  final RequestModel request;
  final double width;
  final double height;
  final double borderRadius;
  final Widget fallback;

  const ListingPhoto({
    super.key,
    required this.request,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!request.hasPhoto) return fallback;
    return FutureBuilder<Uint8List?>(
      future: ref.read(photoRepositoryProvider).getPhoto(request.id),
      builder: (ctx, snap) {
        final bytes = snap.data;
        if (bytes == null) return fallback;
        // Decode at display size, not full photo size: cards show
        // a small tile, so a 300 KB JPEG need not become a
        // multi-megabyte bitmap.
        final dpr = MediaQuery.devicePixelRatioOf(ctx);
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.memory(
            bytes,
            width: width,
            height: height,
            cacheWidth: (width * dpr).round().clamp(1, 2048),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          ),
        );
      },
    );
  }
}
