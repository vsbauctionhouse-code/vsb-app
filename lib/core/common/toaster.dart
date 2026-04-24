import 'package:Galleria/core/constant/colors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

// void showSnackBar(
//   String message,
//   BuildContext? context, {
//   bool isError = false,
//   bool isSuccess = false,
// }) {
//   ScaffoldMessenger.of(NavigationService.context!).showSnackBar(
//     SnackBar(
//       content: Text(message),
//       duration: const Duration(seconds: 2),
//     ),
//   );
// }

void showSnackBar(
  String message,
  BuildContext context, {
  bool isError = false,
  bool isSuccess = false,
}) {
  if (isError) {
    ToastUtil.showErrorToast(message);
  } else if (isSuccess) {
    ToastUtil.showSuccessToast(message);
  } else {
    ToastUtil.showToast(message);
  }
}

class ToastUtil {
  static void showToast(
    String message, {
    Color? backgroundColor,
    Color? textColor,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor ?? Colors.black,
      textColor: textColor ?? Colors.white,
      fontSize: 16.0,
    );
  }

  static void showSuccessToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: themeBlack,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  static void showErrorToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }
}

// void showSnackBar(
//   String message,
//   BuildContext context, {
//   bool isError = false,
//   bool isSuccess = false,
// }) {
//   final scaffoldMessenger = ScaffoldMessenger.of(NavigationService.context!);
//
//   scaffoldMessenger.hideCurrentSnackBar();
//
//   Color bgColor;
//   IconData icon;
//
//   if (isError) {
//     bgColor = Colors.red.shade600;
//     icon = Icons.error_outline;
//   } else if (isSuccess) {
//     bgColor = Colors.green.shade600;
//     icon = Icons.check_circle_outline;
//   } else {
//     bgColor = Colors.black87;
//     icon = Icons.info_outline;
//   }
//
//   final snackBar = SnackBar(
//     behavior: SnackBarBehavior.floating,
//     elevation: 6,
//     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.circular(12),
//     ),
//     backgroundColor: bgColor,
//     duration: const Duration(seconds: 2),
//     content: Row(
//       children: [
//         Icon(icon, color: Colors.white, size: 20),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Text(
//             message,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
//
//   scaffoldMessenger.showSnackBar(snackBar);
// }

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
