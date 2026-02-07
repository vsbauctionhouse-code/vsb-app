import 'package:flutter/material.dart';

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
                fontSize: 12,
                color: labelColor ?? Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
                Icons.arrow_forward_ios,
                size: 12, color: Colors.white
            ),
          ],
        ),
      ),
    );
  }
}

