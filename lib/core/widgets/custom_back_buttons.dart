import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import '../constant/colors.dart';

class CustomBackButtons extends StatelessWidget {
  final VoidCallback? onTap;

  const CustomBackButtons({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => NavigationService.pop(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: themegrey,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.keyboard_backspace_sharp,
          color: Colors.black,
          size: 20,
        ),
      ),
    );
  }
}