import 'package:flutter/material.dart';

import '../constant/colors.dart';

class CustomTabBar extends StatelessWidget {
  final TabController controller;
  final List<String> tabs;
  final Color? themeColors;
  final Color? unselectedColor;
  final TextStyle? labelStyle;
  final TextStyle? unselectedLabelStyle;
  final Function(int)? onTabTap;

  const CustomTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.themeColors,
    this.unselectedColor,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.onTabTap,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      child: TabBar(
        controller: controller,
        isScrollable: false,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorColor: themeColors ?? themeBlack,

        labelColor: themeColors ?? themeBlack,
        unselectedLabelColor: unselectedColor ?? Colors.grey,
        tabAlignment: TabAlignment.fill,
        onTap: onTabTap,
        labelStyle: labelStyle ??
            const TextStyle(
              fontFamily: "medium",
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
        unselectedLabelStyle: unselectedLabelStyle ??
            const TextStyle(
              fontFamily: "medium",
              fontWeight: FontWeight.w400,
              fontSize: 15,
            ),
        tabs: tabs
            .map(
              (text) => Tab(
            child: Center(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}