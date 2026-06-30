import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SvgAsset extends StatelessWidget {
  const SvgAsset({
    super.key,
    required this.svgUrl,
    this.isUsedcolorFilter = true,
    this.assetsColor,
    this.iconColor,
    this.height = 22,
    this.width = 22,
    this.fit = BoxFit.fill,
  });

  final String svgUrl;
  final bool isUsedcolorFilter;
  final Color? assetsColor;
  final double? height;
  final double? width;
  final Color? iconColor;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      color: iconColor,
      height: height,
      width: width,
      fit: fit,
      svgUrl,
      colorFilter: isUsedcolorFilter && iconColor == null && assetsColor != null
          ? ColorFilter.mode(assetsColor!, BlendMode.srcIn)
          : null,
    );
  }
}

class NetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;

  final String fallbackImageUrl;

  const NetworkImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.fill,
    this.borderRadius = 0,
    this.fallbackImageUrl =
    'https://cdn-icons-png.flaticon.com/512/2748/2748558.png',
  });

  @override
  Widget build(BuildContext context) {
    final imageWidget = Image.network(
      imageUrl,
      height: height,
      width: width,
      fit: fit,

      errorBuilder: (context, url, error) =>
          Image.asset(fallbackImageUrl, height: height, width: width, fit: fit),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageWidget,
    );
  }
}

class AssetsImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;
  final BorderRadius? customRadius;
  final String fallbackImageUrl;

  const AssetsImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.fill,
    this.borderRadius = 0,
    this.fallbackImageUrl =
    'https://cdn-icons-png.flaticon.com/512/2748/2748558.png',
    this.customRadius,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    double scaleFactor = screenWidth >= 600 ? 1.5 : 1.0;

    final imageWidget = Image.asset(
      imageUrl,
      height: height != null ? height! * scaleFactor : null,
      width: width != null ? width! * scaleFactor : null,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.network(
          fallbackImageUrl,
          height: height != null ? height! * scaleFactor : null,
          width: width != null ? width! * scaleFactor : null,
          fit: fit,
        );
      },
    );

    return ClipRRect(
      borderRadius: customRadius ?? BorderRadius.circular(borderRadius),
      child: imageWidget,
    );
  }
}

