import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/dimensions.dart';
import '../constant/app_assets.dart';
import '../constant/colors.dart';
import 'custom_app_bar.dart';
import 'custom_text.dart';

class CustomScaffold extends StatelessWidget {
  const CustomScaffold({
    super.key,
    this.title = "",
    this.onBack,
    this.body,
    this.backgroundColor,
    this.backgroundImage,
    this.persistentFooterButton,
    this.bottomNavigationBar,
    this.floatinActionButton,
    this.floatingActionButtonLocation,
    this.appbarBackgroundColor = Colors.transparent,
    this.appbarBackgroundImage,
    this.titleColor = themeBlack,
    this.actions = const [],
    this.isRoundedAppBar = false,
    this.extendBodyBehindAppBar = false,
    this.isGradientAppBar = false,
    this.locationBar = false,
    this.tag,
    this.time,
    this.location,
    this.isTexturedAppBar = false,
    this.appBarChild,
    this.appBarGradient,
    this.textureAppBarHeight = 80,
    this.isAppBarAllowed = true,
    this.darkStatus = true,
  });

  final bool isAppBarAllowed;
  final bool darkStatus;
  final String title;
  final String? tag;
  final String? time;
  final String? location;

  final bool locationBar;

  final VoidCallback? onBack;

  final Widget? body;
  final Widget? bottomNavigationBar;
  final Widget? persistentFooterButton;

  final Color? backgroundColor;
  final String? backgroundImage;

  final List<Widget> actions;

  final Widget? floatinActionButton;

  final Color titleColor;

  final bool isRoundedAppBar;
  final bool extendBodyBehindAppBar;
  final bool isGradientAppBar;
  final bool isTexturedAppBar;

  final FloatingActionButtonLocation? floatingActionButtonLocation;

  final Widget? appBarChild;

  final double textureAppBarHeight;

  final Gradient? appBarGradient;

  final Color appbarBackgroundColor;
  final String? appbarBackgroundImage;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:darkStatus?Brightness.dark: Brightness.light,
        statusBarBrightness: darkStatus? Brightness.dark:Brightness.light,
        systemNavigationBarColor:Colors.white,
        systemNavigationBarIconBrightness: darkStatus? Brightness.dark:Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: true,
        extendBodyBehindAppBar: extendBodyBehindAppBar,

        appBar: isAppBarAllowed
            ? _buildAppBar(context)
            : null,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: backgroundImage != null
              ? BoxDecoration(
            image: DecorationImage(
              image: AssetImage(backgroundImage!),
              fit: BoxFit.cover,
            ),
          )
              : BoxDecoration(
            color: backgroundColor ?? appWhite,
          ),
          child: body,
        ),

        persistentFooterDecoration: const BoxDecoration(
          border: Border.fromBorderSide(BorderSide.none),
        ),

        persistentFooterButtons: persistentFooterButton == null
            ? null
            : [persistentFooterButton!],

        bottomNavigationBar: bottomNavigationBar,

        floatingActionButton: floatinActionButton,

        floatingActionButtonLocation:
        floatingActionButtonLocation ??
            FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  PreferredSizeWidget? _buildAppBar(BuildContext context) {
    if (isGradientAppBar) {
      return PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(10),
          ),
          child: Container(
            height: 130,
            width: screenWidth(context),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(10),
              ),
              color: appWhite,
              gradient: appBarGradient,
            ),
            child: CustomAppBar(
              title: title,
              titleColor: titleColor,
              onBack: onBack,
              isRounded: true,
              appbarBackgroundImage: appbarBackgroundImage,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Divider(
                      color: themegrey,
                      height: 1,
                    ),
                    HeightGap(gap: 0.01),

                    if (locationBar) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              AppAssets.profileIcon,
                              width: 14,
                              height: 16,
                            ),
                            WidthGap(gap: 0.01),
                            Expanded(
                              child: CustomText(
                                text: location ?? "",
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                color: themeBlack.withValues(
                                  alpha: 0.8,
                                ),
                              ),
                            ),
                            WidthGap(gap: 0.06),
                            CustomText(
                              text: time ?? "",
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                              color: themeBlack.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      CustomText(
                        text: tag ?? "",
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        color: themeBlack.withValues(
                          alpha: 0.8,
                        ),
                      ),
                    ],

                    HeightGap(gap: 0.01),
                  ],
                ),
              ),
              actions: actions,
              appbarBackgroundColor: Colors.transparent,
            ),
          ),
        ),
      );
    }

    if (isRoundedAppBar) {
      return PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: CustomAppBar(
          title: title,
          titleColor: titleColor,
          onBack: onBack,
          actions: actions,
          bottom: appBarChild == null
              ? null
              : PreferredSize(
            preferredSize: const Size.fromHeight(40),
            child: appBarChild!,
          ),
          appbarBackgroundColor: appbarBackgroundColor,
          appbarBackgroundImage: appbarBackgroundImage,
          appBarGradient: appBarGradient,
          isRounded: true,
        ),
      );
    }

    if (isTexturedAppBar) {
      return PreferredSize(
        preferredSize: Size.fromHeight(textureAppBarHeight),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(10),
          ),
          child: Container(
            width: screenWidth(context),
            color: themeBlack,
            child: Stack(
              children: [
                CustomAppBar(
                  title: title,
                  titleColor: titleColor,
                  onBack: onBack,
                  actions: actions,
                  appbarBackgroundColor: Colors.transparent,
                  appbarBackgroundImage: appbarBackgroundImage,
                ),

                if (appBarChild != null)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: appBarChild!,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return CustomAppBar(
      title: title,
      titleColor: titleColor,
      onBack: onBack,
      actions: actions,
      appbarBackgroundColor: appbarBackgroundColor,
      appbarBackgroundImage: appbarBackgroundImage,
    );
  }
}