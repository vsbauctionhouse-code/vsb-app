import 'package:flutter/material.dart';

class BottomActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final double borderRadius;

  const BottomActionButton({super.key,
    required this.label,
    required this.onTap,
    this.borderRadius = 12
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.black,fontSize: 14,fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}