import 'package:flutter/material.dart';

import '../constant/colors.dart';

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

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.height = 36,
    this.radius = 8,
    this.backgroundColor = themeBlack,
    this.textColor = appWhite,
    this.fontWeight = FontWeight.w600,
    this.fontSize = 14,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
          isDisabled ? Colors.grey.shade400 : backgroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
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
    final maxWidth = MediaQuery.of(context).size.width - 80;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.black,
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Center(
            child: Text(
              "Swipe to Start Submission",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade200,
              ),
            ),
          ),

          GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                dragPosition += details.delta.dx;
                if (dragPosition < 0) dragPosition = 0;
                if (dragPosition > maxWidth) dragPosition = maxWidth;
              });
            },
            onHorizontalDragEnd: (_) {
              if (dragPosition > maxWidth * 0.9) {
                widget.onComplete();
              }
              setState(() => dragPosition = 0);
            },
            child: Container(
              margin: EdgeInsets.only(left: dragPosition),
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: appWhite,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
