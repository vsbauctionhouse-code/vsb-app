import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:Galleria/modules/sell_with_us/sell/sell_screen.dart';

class SellWithUsSection extends StatelessWidget {
  final bool isGuestUser;
  final VoidCallback onRequireLogin;

  const SellWithUsSection({
    super.key,
    required this.isGuestUser,
    required this.onRequireLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 8,
      ),
      child: AppButton(
        backgroundColor: primaryColor,
        textColor: themeBlack,
        text: 'Sell item with us',
        height: 40,
        onTap: () {
          if (isGuestUser) {
            onRequireLogin();
            return;
          }
         NavigationService.push(const SellScreen(),);
        },
      ),
    );
  }
}