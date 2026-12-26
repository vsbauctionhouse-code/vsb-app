import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'custom_shimmer.dart';

class CustomCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;

  final String fallbackImageUrl;

  /// Set to true where the user can zoom, so the photo is loaded sharper.
  final bool zoomable;

  const CustomCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.fill,
    this.borderRadius = 12,
    this.fallbackImageUrl =
        'https://cdn-icons-png.flaticon.com/512/2748/2748558.png',
    this.zoomable = false,
  });

  /// Photos can be 7000 pixels wide and use over 100 MB of memory each.
  /// Loading them at the size shown on screen keeps the app smooth.
  int _loadWidth(BuildContext context, double boxWidth, double boxHeight) {
    final media = MediaQuery.of(context);
    double size = boxWidth.isFinite ? boxWidth : media.size.width;

    // A wide photo that fills a tall box needs more than the box width.
    if (boxHeight.isFinite && boxHeight * 1.5 > size) size = boxHeight * 1.5;
    if (zoomable) size = media.size.width * 2.5;

    return (size * media.devicePixelRatio).round().clamp(1, 3000);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    double scaleFactor = screenWidth >= 600 ? 1.5 : 1.0;

    final double scaledHeight =
        height != null ? height! * scaleFactor : height ?? 45;
    final double scaledWidth =
        width != null ? width! * scaleFactor : screenWidth;

    final imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      memCacheWidth: _loadWidth(context, scaledWidth, scaledHeight),
      height: scaledHeight,
      width: scaledWidth,
      fit: fit,
      placeholder:
          (context, url) => CustomShimmer(
            child: Container(
              height: scaledHeight,
              width: scaledWidth,

              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
          ),
      errorWidget:
          (context, url, error) => CachedNetworkImage(
            imageUrl: fallbackImageUrl,
            height: scaledHeight,
            useOldImageOnUrlChange: true,
            width: scaledWidth,
            fit: fit,
          ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageWidget,
    );
  }
}