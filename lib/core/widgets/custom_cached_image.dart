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

  const CustomCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.fill,
    this.borderRadius = 12,
    this.fallbackImageUrl =
        'https://cdn-icons-png.flaticon.com/512/2748/2748558.png',
  });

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