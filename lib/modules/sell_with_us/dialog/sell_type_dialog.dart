import 'package:flutter/material.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';

enum SellType { sellWithUs, privateSell }

class SellTypeDialog extends StatelessWidget {
  const SellTypeDialog({super.key});

  static Future<SellType?> show(BuildContext context) {
    return showDialog<SellType>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const SellTypeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: appWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'How would you like to sell?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: themeBlack,
                fontFamily: AppFonts.helvetica,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose an option to continue',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: themeBlack.withValues(alpha: 0.7),
                fontFamily: AppFonts.helvetica,
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              backgroundColor: primaryColor,
              textColor: themeBlack,
              text: 'Sell with Us',
              height: 44,
              onTap: () => Navigator.of(context).pop(SellType.sellWithUs),
            ),
            const SizedBox(height: 12),
            AppButton(
              backgroundColor: themeBlack,
              textColor: appWhite,
              text: 'Private Sale',
              height: 44,
              onTap: () => Navigator.of(context).pop(SellType.privateSell),
            ),
          ],
        ),
      ),
    );
  }
}