import 'dart:math' as math;

import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../modules/auctions/provider/follow_provider.dart';
import '../constant/app_assets.dart';
import '../constant/colors.dart';
import '../utils/is_login.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double height;
  final double radius;
  final Color backgroundColor;
  final Color textColor;
  final FontWeight fontWeight;
  final double fontSize;
  final bool isDisabled;
  final bool isLoading;
  final int maxLines;
  final TextOverflow overflow;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.height = 36,
    this.radius = 8,
    this.backgroundColor = primaryColor,
    this.textColor = themeBlack,
    this.fontWeight = FontWeight.w600,
    this.fontSize = 14,
    this.isDisabled = false,
    this.isLoading = false,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: (isDisabled || isLoading) ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        child: isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(
          text,
          maxLines: maxLines,
          overflow: overflow,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
            fontFamily: AppFonts.helvetica,
            fontWeight: fontWeight,
          ),
        ),
      ),
    );
  }
}




class SwipeToStartButton extends StatefulWidget {
  final VoidCallback onComplete;

  const SwipeToStartButton({super.key, required this.onComplete});

  @override
  State<SwipeToStartButton> createState() => _SwipeToStartButtonState();
}

class _SwipeToStartButtonState extends State<SwipeToStartButton> {
  double dragPosition = 0;

  @override
  Widget build(BuildContext context) {
    final double buttonHeight = 56;
    final double knobSize = 44;
    final double horizontalPadding = 6;

    final maxWidth = MediaQuery.of(context).size.width -(horizontalPadding * 2) - knobSize;

    final textOpacity = 1 - (dragPosition / maxWidth).clamp(0.0, 1.0);// Fade text as swipe progresses

    return Container(
      height: buttonHeight,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 100),
              opacity: textOpacity,
              child: Text(
                "Swipe to Start Submission",
                style: TextStyle(
                  fontSize: 13,fontWeight: FontWeight.w400,color: themeBlack,fontFamily: AppFonts.helvetica),
              ),
            ),
          ),

          // Swipe Knob
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                dragPosition += details.delta.dx;
                dragPosition = dragPosition.clamp(0, maxWidth);
              });
            },
            onHorizontalDragEnd: (_) {
              if (dragPosition > maxWidth * 0.9) {
                widget.onComplete();
              }
              setState(() => dragPosition = 0); // Reset smoothly
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: EdgeInsets.only(left: dragPosition),
              height: knobSize,
              width: knobSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: const Icon(
                Icons.arrow_forward,color: Colors.black,size: 20),
            ),
          ),
        ],
      ),
    );
  }
}


class FollowButton extends StatelessWidget {

  final String? lotId;
  final String? productId;
  final String? auctionId;
  final Color buttonColor;
  final Color followingButtonColor;
  final Color buttonTextColor;
  final Color followingButtonTextColor;
  final bool initialFollowing;

  const FollowButton({
    super.key,
    this.lotId,
    this.productId,
    this.auctionId,
    this.initialFollowing = false,
    this.buttonColor = themeBlack,
    this.followingButtonColor = greyColor,
    this.followingButtonTextColor = themeBlack,
    this.buttonTextColor = lightWhite
  });

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<FollowProvider>();

    bool isFollowing = initialFollowing;

    if (productId != null) {
      isFollowing = provider.isFollowingProduct(productId!);
    }

    if (lotId != null) {
      isFollowing = provider.isFollowingLot(lotId!);
    }

    return GestureDetector(
      onTap: () {
        if (requireLogin()) {
          return;
        }
        provider.toggleFollow(
          context: context,
          productId: productId,
          lotId: lotId,
          auctionId: auctionId,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: isFollowing ? followingButtonColor : buttonColor,
          borderRadius: BorderRadius.circular(20),
          border: isFollowing
              ? Border.all(color: buttonColor)
              : null,
        ),
        child: Text(
          isFollowing ? "Following" : "Follow",
          style: TextStyle(
            color: isFollowing ? followingButtonTextColor : buttonTextColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class CustomProgressIndicator extends StatefulWidget {
  const CustomProgressIndicator({
    super.key,
    this.color = primaryColor,
    this.height = 40,
    this.progressColor = Colors.white,
  });
  final Color? color;
  final Color? progressColor;
  final double height;
  @override
  State<CustomProgressIndicator> createState() => _CustomProgressIndicatorState();
}

class _CustomProgressIndicatorState extends State<CustomProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late CurvedAnimation _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = CurvedAnimation(parent: _controller, curve: Curves.linear);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value * 2 * math.pi,
          child: Center(
            child: Image.asset(
              height: widget.height * 0.9,
              AppAssets.loaderImage,
              color: widget.color,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        );
      },
    );
  }
}