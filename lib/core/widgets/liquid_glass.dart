import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlass extends StatelessWidget {
  final Widget child;

  final double blur;
  final double opacity;
  final Color color;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool isLiquidEnable;
  final double refraction;
  final double depth;
  final double dispersion;
  final double frost;
  final double reflection;

  final double lightAngle;
  final double lightIntensity;

  const LiquidGlass({
    super.key,
    required this.child,
    this.blur = 5.0,
    this.opacity = 0.15,
    this.color = Colors.white,
    this.borderRadius,
    this.padding,
    this.isLiquidEnable = true,
    this.refraction = 0.63,
    this.depth = 0.54,
    this.dispersion = 0.79,
    this.frost = 0.27,
    this.reflection = 0.8,
    this.lightAngle = -45.0,
    this.lightIntensity = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadiusValue = borderRadius ?? BorderRadius.circular(40);

    return isLiquidEnable
        ? RepaintBoundary(
            child: ClipRRect(
              borderRadius: borderRadiusValue,
              child: Stack(
                children: [
                  BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 2 + frost * 2,
                      sigmaY: 2 + frost * 2,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: opacity),
                        borderRadius: borderRadiusValue,
                      ),
                      padding: padding,
                      child: child,
                    ),
                  ),

                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _RefractionBorderPainter(
                          refraction: refraction,
                          dispersion: dispersion,
                          reflection: reflection,
                          borderRadius: borderRadiusValue,
                          lightAngle: lightAngle,
                          lightIntensity: lightIntensity,
                        ),
                      ),
                    ),
                  ),

                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: borderRadiusValue,
                          border: Border.all(color: color.withValues(alpha: 0.1)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white == color
                                  ? Colors.black.withValues(alpha: 0.25 * depth)
                                  : Colors.white.withValues(alpha: 0.25 * depth),
                              offset: Offset(0, 3 * depth),
                              blurRadius: 8 * depth,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : child;
  }
}

class _RefractionBorderPainter extends CustomPainter {
  final double refraction;
  final double dispersion;
  final double reflection;
  final double lightAngle;
  final double lightIntensity;
  final BorderRadius borderRadius;

  _RefractionBorderPainter({
    required this.refraction,
    required this.dispersion,
    required this.reflection,
    required this.borderRadius,
    required this.lightAngle,
    required this.lightIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    final radians = (lightAngle) * pi / 180;

    final begin = Alignment(-cos(radians), -sin(radians));
    final end = Alignment(cos(radians), sin(radians));

    final paint = Paint()
      ..shader = LinearGradient(
        begin: begin,
        end: end,
        colors: [
          Colors.white.withValues(alpha: 0.4 * refraction * lightIntensity),
          Colors.cyan.withValues(alpha: 0.2 * dispersion * lightIntensity),
          Colors.purple.withValues(alpha: 0.2 * dispersion * lightIntensity),
          Colors.white.withValues(alpha: 0.3 * reflection * lightIntensity),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _RefractionBorderPainter oldDelegate) {
    return refraction != oldDelegate.refraction ||
        dispersion != oldDelegate.dispersion ||
        reflection != oldDelegate.reflection ||
        lightAngle != oldDelegate.lightAngle ||
        lightIntensity != oldDelegate.lightIntensity ||
        borderRadius != oldDelegate.borderRadius;
  }
}