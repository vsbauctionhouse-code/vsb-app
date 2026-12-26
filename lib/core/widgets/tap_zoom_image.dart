import 'package:flutter/material.dart';

/// Zooms a photo into the exact spot the user taps. Tapping again zooms out.
/// Two-finger zoom keeps working, and a zoomed photo can be moved with one finger.
class TapZoomImage extends StatefulWidget {
  final Widget child;
  final double tapScale;
  final double maxScale;

  /// Tells the parent when the photo is zoomed, so it can stop page swiping
  /// and let the finger move the photo instead.
  final ValueChanged<bool>? onZoomChanged;

  const TapZoomImage({
    super.key,
    required this.child,
    this.tapScale = 2.5,
    this.maxScale = 4.0,
    this.onZoomChanged,
  });

  @override
  State<TapZoomImage> createState() => _TapZoomImageState();
}

class _TapZoomImageState extends State<TapZoomImage>
    with SingleTickerProviderStateMixin {
  final TransformationController _controller = TransformationController();
  late final AnimationController _animationController;
  Animation<Matrix4>? _animation;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
        final animation = _animation;
        if (animation != null) _controller.value = animation.value;
      });
    _controller.addListener(_checkZoom);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _checkZoom() {
    final isZoomed = _controller.value.getMaxScaleOnAxis() > 1.01;
    if (isZoomed == _isZoomed) return;
    _isZoomed = isZoomed;
    widget.onZoomChanged?.call(isZoomed);
  }

  void _onTapUp(TapUpDetails details) {
    // The second tap of a quick double tap must not undo the first one.
    if (_animationController.isAnimating) return;

    final Matrix4 target;
    if (_isZoomed) {
      target = Matrix4.identity();
    } else {
      // Keeps the tapped spot under the finger while the photo grows.
      final spot = details.localPosition;
      final scale = widget.tapScale;
      target = Matrix4.identity()
        ..setEntry(0, 0, scale)
        ..setEntry(1, 1, scale)
        ..setEntry(0, 3, -spot.dx * (scale - 1))
        ..setEntry(1, 3, -spot.dy * (scale - 1));
    }

    _animation = Matrix4Tween(begin: _controller.value, end: target).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: _onTapUp,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 1.0,
        maxScale: widget.maxScale,
        clipBehavior: Clip.none,
        onInteractionStart: (_) => _animationController.stop(),
        child: widget.child,
      ),
    );
  }
}
