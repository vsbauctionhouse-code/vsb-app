import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../constant/app_fonts.dart';
import '../constant/colors.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final double? height;
  final TextAlign textAlign;
  final FontStyle? fontStyle;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDecoration? decoration;
  final double? letterSpacing;
  final Color? decorationColor;

  const CustomText(
      {super.key,
      required this.text,
      this.fontSize = 16,
      this.color = themeBlack,
      this.fontWeight = FontWeight.normal,
      this.height,
      this.textAlign = TextAlign.start,
      this.fontStyle,
      this.maxLines,
      this.overflow,
      this.decoration,
      this.decorationColor,
      this.letterSpacing});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
          fontFamily: AppFonts.helvetica,
          fontStyle: fontStyle,
          fontSize: fontSize,
          height: height,
          decoration: decoration,
          decorationColor: decorationColor,
          color: color,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing),
    );
  }


}

class CustomSpanText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final Color boldColor;
  final FontWeight fontWeight;
  final FontWeight boldFontWeight;
  final double? height;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDecoration? decoration;
  final double? letterSpacing;
  final VoidCallback? onBoldTap;
  final TextDecoration? boldDecoration;

  const CustomSpanText(
      this.text, {
        super.key,
        this.fontSize = 13,
        this.color = themeBlack,
        this.boldColor = themeBlack,
        this.fontWeight = FontWeight.w400,
        this.boldFontWeight = FontWeight.w800,
        this.height = 1.2,
        this.textAlign = TextAlign.start,
        this.maxLines,
        this.overflow,
        this.decoration,
        this.letterSpacing,
        this.onBoldTap,
        this.boldDecoration,
      });

  double _getResponsiveFontSize(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth >= 600 ? fontSize * 1.4 : fontSize;
  }

  List<InlineSpan> _parseText(BuildContext context) {
    final List<InlineSpan> spans = [];
    final RegExp regExp = RegExp(r'<b>(.*?)<\/b>', dotAll: true);
    final matches = regExp.allMatches(text);

    int start = 0;
    for (final match in matches) {
      if (match.start > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, match.start),
            style: _defaultStyle(context),
          ),
        );
      }

      final boldText = match.group(1);
      spans.add(
          TextSpan(
              text: boldText,
              style: _boldStyle(context),
              recognizer: onBoldTap != null
                ? (TapGestureRecognizer()..onTap = onBoldTap)
                : null,
          ));

      start = match.end;
    }

    if (start < text.length) {
      spans.add(
        TextSpan(text: text.substring(start), style: _defaultStyle(context)),
      );
    }

    return spans;
  }

  TextStyle _defaultStyle(BuildContext context) {
    return TextStyle(
      fontSize: _getResponsiveFontSize(context),
      color: color,
      fontWeight: fontWeight,
      fontFamily: AppFonts.helvetica,
      height: height,
      decoration: decoration,
      letterSpacing: letterSpacing,
    );
  }

  TextStyle _boldStyle(BuildContext context) {
    return TextStyle(
      fontSize: _getResponsiveFontSize(context),
      color: boldColor,
      fontWeight: boldFontWeight,
      fontFamily: AppFonts.helvetica,
      height: height,
      decoration: boldDecoration,
      letterSpacing: letterSpacing,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      text: TextSpan(children: _parseText(context)),
    );
  }
}

class CustomTextRow extends StatelessWidget {
  final String title;
  final String value;
  final double titleFontSize;
  final double valueFontSize;
  final Color titleColor;
  final Color valueColor;
  final FontWeight titleWeight;
  final FontWeight valueWeight;
  final FontStyle titleStyle;
  final FontStyle valueStyle;
  final VoidCallback? onTitleTap;
  final VoidCallback? onValueTap;

  const CustomTextRow({
    super.key,
    required this.title,
    required this.value,
    this.titleFontSize = 14,
    this.valueFontSize = 14,
    this.titleColor = themeBlack,
    this.valueColor = themeBlack,
    this.titleWeight = FontWeight.w700,
    this.valueWeight = FontWeight.w400,
    this.titleStyle = FontStyle.normal,
    this.valueStyle = FontStyle.normal,
    this.onTitleTap,
    this.onValueTap,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: title,
            style: TextStyle(
              fontSize: titleFontSize,
              color: titleColor,
              fontFamily: AppFonts.helvetica,
              fontWeight: titleWeight,
              fontStyle: titleStyle,
            ),
            recognizer: onTitleTap != null
                ? (TapGestureRecognizer()..onTap = onTitleTap)
                : null,
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: valueFontSize,
              color: valueColor,
              fontFamily: AppFonts.helvetica,
              fontWeight: valueWeight,
              fontStyle: valueStyle,
            ),
            recognizer: onValueTap != null
                ? (TapGestureRecognizer()..onTap = onValueTap)
                : null,
          ),
        ],
      ),
    );
  }
}


