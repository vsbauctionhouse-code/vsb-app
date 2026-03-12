import 'package:flutter/material.dart';

void showSnackBar(
    String message,
    BuildContext context, {
      bool isError = false,
      bool isSuccess = false,
    }) {
  final scaffoldMessenger = ScaffoldMessenger.of(context);

  scaffoldMessenger.hideCurrentSnackBar();

  Color bgColor;
  IconData icon;

  if (isError) {
    bgColor = Colors.red.shade600;
    icon = Icons.error_outline;
  } else if (isSuccess) {
    bgColor = Colors.green.shade600;
    icon = Icons.check_circle_outline;
  } else {
    bgColor = Colors.black87;
    icon = Icons.info_outline;
  }

  final snackBar = SnackBar(
    behavior: SnackBarBehavior.floating,
    elevation: 6,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    backgroundColor: bgColor,
    duration: const Duration(seconds: 2),
    content: Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );

  scaffoldMessenger.showSnackBar(snackBar);
}

// void showSnackBar(
//     String message,
//     BuildContext context,
//     {bool isFailed = true}) {
//   final scaffoldMessenger = ScaffoldMessenger.of(context);
//   scaffoldMessenger.hideCurrentSnackBar();
//   final snackBar = SnackBar(
//     content:
//     Text( message,
//       style: TextStyle(
//           color: !isFailed ? Colors.white : Colors.black),
//     ),
//     duration: const Duration(seconds: 3),
//     behavior: SnackBarBehavior.floating,
//     backgroundColor: isFailed ? Colors.green : themeYellow, );
//   scaffoldMessenger.showSnackBar(snackBar); }