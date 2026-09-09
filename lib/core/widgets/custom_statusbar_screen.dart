import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constant/colors.dart';

class CustomStatusbarScreen extends StatelessWidget {
  const CustomStatusbarScreen({super.key, required this.child,  this.darkStatus = true, this.navigationColor});

  final Widget child;
  final bool darkStatus;
  final Color? navigationColor;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value:  SystemUiOverlayStyle(






          statusBarColor: Colors.transparent,
          statusBarIconBrightness:darkStatus?Brightness.dark: Brightness.light,
          statusBarBrightness: darkStatus? Brightness.dark:Brightness.light,
          systemNavigationBarColor:navigationColor?? appWhite,
          systemNavigationBarIconBrightness: darkStatus? Brightness.dark:Brightness.light,
        ),


      child: child,);
  }
}
