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
