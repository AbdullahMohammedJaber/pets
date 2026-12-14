import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_colors.dart';

/// Shows a picture from an asset path, a URL or a local file path (e.g. a
/// photo picked on the device). URLs show a small progress ring while they
/// download and fade in; [fallback] (or a soft box) shows when there's none
/// or it fails.
class AppImage extends StatelessWidget {
  final String? source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? radius;
  final Widget? fallback;
  final Alignment alignment;

  const AppImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.fallback,
    this.alignment = Alignment.center,
  });

  Widget _placeholder() =>
      fallback ??
      Container(width: width, height: height, color: AppColors.fieldBorder);

  /// A soft tinted box with a small ring that fills as the download goes,
  /// scaled to the picture (tiny icons get a tiny ring).
  Widget _loading(ImageChunkEvent progress) {
    final total = progress.expectedTotalBytes;
    final side = [width, height].whereType<double>().fold<double?>(
      null,
      (a, b) => a == null || b < a ? b : a,
    );
    final ring = ((side ?? 60) * 0.32).clamp(10.0, 26.0);
    return Container(
      width: width,
      height: height,
      color: AppColors.primaryTint,
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: ring,
        child: CircularProgressIndicator(
          value:
              total == null || total == 0
                  ? null
                  : progress.cumulativeBytesLoaded / total,
          strokeWidth: ring < 16 ? 1.5 : 2.2,
          strokeCap: StrokeCap.round,
          color: AppColors.primary,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final src = source;
    Widget image;
    if (src == null || src.isEmpty) {
      image = _placeholder();
    } else if (src.startsWith('http')) {
      image = Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _placeholder(),
        loadingBuilder:
            (context, child, progress) =>
                progress == null ? child : _loading(progress),
        // Fades in once downloaded; cached pictures show at once.
        frameBuilder:
            (context, child, frame, wasSynchronouslyLoaded) =>
                wasSynchronouslyLoaded
                    ? child
                    : AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      child: child,
                    ),
      );
    } else if (src.startsWith('assets/')) {
      image = Image.asset(
        src,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      image = Image.file(
        File(src),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    if (radius == null) return image;
    return ClipRRect(borderRadius: radius!, child: image);
  }
}
