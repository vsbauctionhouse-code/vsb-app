import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/modules/Profile/Bidding/bidding_screen.dart';
import 'package:Galleria/modules/Profile/profile_section/screen/profile_screen.dart';
import 'package:Galleria/modules/Profile/purchase_history/purchase_history.dart';
import 'package:Galleria/modules/home/home_screen/page/Home_screen.dart';
import 'package:Galleria/modules/home/search_screen/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constant/app_assets.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/widgets/assets_previewer.dart';
import '../../../core/widgets/custom_text.dart';
import '../provider/bottom_tabs_provider.dart';

class DashboardTabScreen extends StatefulWidget {
  const DashboardTabScreen({super.key});

  @override
  State<DashboardTabScreen> createState() => _DashboardTabScreenState();
}

class _DashboardTabScreenState extends State<DashboardTabScreen> {
  final List<BottomTab> tabs = [
    BottomTab(
      label: "Home",
      icon: AppAssets.homeIcon,
      activeIcon: AppAssets.homeIcon,
      screen: const HomeScreen(),
    ),
    BottomTab(
      label: "My Bids",
      icon: AppAssets.bidsIcon,
      activeIcon: AppAssets.bidsIcon,
      screen: const BiddingScreen(isTab: true),
    ),
    BottomTab(
      label: "Search",
      icon: AppAssets.searchIcon,
      activeIcon: AppAssets.searchIcon,
      screen: const SearchScreen(isTab: true),
    ),
    BottomTab(
      label: "History",
      icon: AppAssets.historyIcon,
      activeIcon: AppAssets.historyIcon,
      screen: const PurchaseHistory(isTab: true),
    ),
    BottomTab(
      label: "Profile",
      icon: AppAssets.profileIcon,
      activeIcon: AppAssets.profileIcon,
      screen: const ProfileScreen(isTab: true),
    ),
  ];

  int displayedIndex = 0;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    final tabProvider = context.watch<BottomTabsProvider>();
    final currentIndex = tabProvider.currentIndex;

    if (displayedIndex != currentIndex) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          setState(() {
            displayedIndex = currentIndex;
          });
        }
      });
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        bottomTabsProvider().canPopScreen(context);
      },
      child: Scaffold(
        body: tabs[currentIndex].screen,

        bottomNavigationBar: Container(
          color:lightWhite,
          child: SafeArea(
            child: Container(
              height: 90,
              padding: const EdgeInsets.only(bottom: 10),
              decoration: const BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.vertical(top:Radius.circular(12),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / tabs.length;

                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        left: currentIndex * itemWidth,
                        width: itemWidth,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          margin: const EdgeInsets.only(left:4, right:4,bottom: 4),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      Row(
                        children: List.generate(tabs.length * 2 - 1, (index) {
                          if (index.isOdd) {
                            return Container(
                              height: 60,
                              width: 1,
                              color: themeBlack.withValues(alpha: 0.04),
                            );
                          }
                          return Expanded(child: Container());
                        }),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(tabs.length, (index) {
                          final tab = tabs[index];
                          final isActive = displayedIndex == index;
                          return Expanded(
                            child: InkWell(
                              onTap: () {
                                tabProvider.updateIndex(index);
                              },
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgAsset(
                                    svgUrl: isActive ? tab.activeIcon : tab.icon,
                                    height: 18,
                                  ),
                                  const SizedBox(height: 6),
                                  CustomText(
                                    text: tab.label,
                                    fontSize: 11,
                                    fontWeight: isActive
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: themeBlack2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// class DashboardTabScreen extends StatefulWidget {
//   const DashboardTabScreen({super.key});
//
//   @override
//   State<DashboardTabScreen> createState() => _DashboardTabScreenState();
// }
//
// class _DashboardTabScreenState extends State<DashboardTabScreen> {
//
//
//   final List<BottomTab> tabs = [
//     BottomTab(
//       label: "Home",
//       icon: AppAssets.homeIcon,
//       activeIcon: AppAssets.homeIcon,
//       screen: HomeScreen(),
//     ),
//     BottomTab(
//       label: "My Bids",
//       icon: AppAssets.bidsIcon,
//       activeIcon: AppAssets.bidsIcon,
//       screen: BiddingScreen(isTab: true),
//     ),
//     BottomTab(
//       label: "Search",
//       icon: AppAssets.searchIcon,
//       activeIcon: AppAssets.searchIcon,
//       screen: SearchScreen(isTab: true),
//     ),
//
//     BottomTab(
//       label: "History",
//       icon: AppAssets.historyIcon,
//       activeIcon: AppAssets.historyIcon,
//       screen: PurchaseHistory(isTab: true),
//     ),
//
//     BottomTab(
//       label: "Profile",
//       icon: AppAssets.profileIcon,
//       activeIcon: AppAssets.profileIcon,
//       screen: ProfileScreen(isTab: true),
//     ),
//   ];
//
//   int displayedIndex = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarBrightness: Brightness.light,
//         statusBarIconBrightness: Brightness.light,
//       ),
//     );
//     final tabProvider = context.watch<BottomTabsProvider>();
//     final currentIndex = tabProvider.currentIndex;
//
//     if (displayedIndex != currentIndex) {
//       Future.delayed(const Duration(milliseconds: 200), () {
//         if (mounted) {
//           setState(() {
//             displayedIndex = currentIndex;
//           });
//         }
//       });
//     }
//
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) {
//         bottomTabsProvider().canPopScreen(context);
//       },
//       child: Scaffold(
//         body: tabs[currentIndex].screen,
//         bottomNavigationBar: Container(
//           height: 74,
//           padding: const EdgeInsets.only(bottom: 0, top: 10),
//           decoration: const BoxDecoration(
//             color: cardBgColor,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(10))
//             //border: Border(top: BorderSide(color: cardBgColor, width: .2)),
//           ),
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final itemWidth = constraints.maxWidth / tabs.length;
//
//               return Stack(
//                 alignment: Alignment.centerLeft,
//                 children: [
//                   AnimatedPositioned(
//                     duration: const Duration(milliseconds: 200),
//                     curve: Curves.easeInOut,
//                     left: currentIndex * itemWidth + (itemWidth - 80) / 2,
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: primaryColor,
//                         borderRadius: BorderRadius.circular(10)
//                       ),
//                       height: 60,
//                       width: 80,
//                       padding: const EdgeInsets.symmetric(vertical: 4),
//                     ),
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: List.generate(tabs.length, (index) {
//                       final tab = tabs[index];
//                       final isActive = displayedIndex == index;
//                       return InkWell(
//                         onTap: () {
//                           tabProvider.updateIndex(index);
//                         },
//                         splashColor: Colors.transparent,
//                         highlightColor: Colors.transparent,
//                         child: SizedBox(
//                           height: 60,
//                           width: 80,
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               SvgAsset(
//                                 svgUrl: isActive ? tab.activeIcon : tab.icon,
//                                 height: isActive ? 24 : 22,
//                               ),
//                               const SizedBox(height: 4),
//                               CustomText(
//                                 text: tab.label,
//                                 fontSize: 11,
//                                 fontWeight: isActive
//                                     ? FontWeight.w700
//                                     : FontWeight.w500,
//                                 color: themeBlack2,
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     }),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }

class BottomTab {
  final String label;
  final String icon;
  final String activeIcon;
  final Widget screen;

  BottomTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.screen,
  });
}
