import 'package:flutter/material.dart';

import '../constant/colors.dart';

void showSnackBar(String message, BuildContext context,
    {bool isFailed = true}) {
  final scaffoldMessenger = ScaffoldMessenger.of(context);
  scaffoldMessenger.hideCurrentSnackBar();
  final snackBar = SnackBar(
    content: Text(
      message,
      style: TextStyle(color: !isFailed ? Colors.white : Colors.black),
    ),
    duration: const Duration(seconds: 3),
    behavior: SnackBarBehavior.floating,
    backgroundColor: isFailed ? Colors.green : themeYellow,
  );

  scaffoldMessenger.showSnackBar(snackBar);
}