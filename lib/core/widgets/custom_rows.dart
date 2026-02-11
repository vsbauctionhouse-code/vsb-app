import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:flutter/material.dart';
import '../constant/colors.dart';

class PriceRowContainer extends StatelessWidget {
  final String label;
  final String amount;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;

  const PriceRowContainer({
    super.key,
    required this.label,
    required this.amount,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: labelColor ?? Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 13,
              color: amountColor ?? Colors.black,
              fontWeight: amountWeight ?? FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryRowContainer extends StatelessWidget {
  final String label;
  final String amount;

  final String? circleText;
  final String? bottomRightText;

  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;
  final Color? circleColor;

  const HistoryRowContainer({
    super.key,
    required this.label,
    required this.amount,
    this.circleText,
    this.bottomRightText,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
    this.circleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (circleText != null)
                    Container(
                      height: 30,
                      width: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: circleColor ?? Colors.black,
                      ),
                      child: Text(
                        circleText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                  if (circleText != null) const SizedBox(width: 10),

                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            color: labelColor ?? Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          amount,
                          style: TextStyle(
                            fontSize: 13,
                            color: amountColor ?? Colors.black,
                            fontWeight: amountWeight ?? FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (bottomRightText != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              bottomRightText!,
              style:  TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: AppFonts.timesNewRoman,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ],
    );
  }
}


class InfoRowContainer extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;
  final VoidCallback? onTap;

  const InfoRowContainer({
    super.key,
    required this.label,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,fontFamily: AppFonts.timesNewRoman,
                color: labelColor ?? appWhite,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
                Icons.arrow_forward_ios,
                size: 12, color: appWhite
            ),
          ],
        ),
      ),
    );
  }
}

