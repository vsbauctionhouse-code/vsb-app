import 'package:Galleria/core/widgets/custom_back_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constant/colors.dart';
import 'custom_text.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final double height;
  final Color titleColor;
  final bool isRounded;
  final Color appbarBackgroundColor;
  final PreferredSizeWidget? bottom;
  final Gradient? appBarGradient;
  final String? appbarBackgroundImage;
  final bool darkStatus;

  const CustomAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
    this.height = 60,
      this.darkStatus = false,
    this.titleColor = themeBlack,
    this.appbarBackgroundImage,
    this.isRounded = false,
    this.appBarGradient,
    this.appbarBackgroundColor = Colors.transparent, this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    if (!isRounded) {

      return AppBar(
        actions: actions,
        backgroundColor: appbarBackgroundColor,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        bottom: bottom,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: CustomBackButtons(onTap: onBack),
        ),
        title: CustomText(
          text: title,
          fontSize: 17,
          color: titleColor,
          fontWeight: FontWeight.w500,
        ),
      );
    }
return  SizedBox(
  height: height+30,
  child: ClipRRect(
    borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),
    child: Container(
      decoration: BoxDecoration(
        // color: Colors.white,
        // gradient: appBarGradient,
        color: appbarBackgroundImage == null
            ? (appbarBackgroundColor)
            : null,
        gradient: appBarGradient,
        image: appbarBackgroundImage != null
            ? DecorationImage(
          image: AssetImage(appbarBackgroundImage!),
          fit: BoxFit.cover,
        )
            : null,
      ),
      child: AppBar(
        actions: actions,
        scrolledUnderElevation: 0,
        backgroundColor: appbarBackgroundColor,
        elevation: 0,
        bottom: bottom,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: CustomBackButtons(onTap: onBack),
        ),
        title: CustomText(
          text: title,
          fontSize: 17,
          color: titleColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
  ),
   );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
