// import 'package:flutter/material.dart';
// import '../../../core/common/dimensions.dart';
// import '../../../core/constant/app_assets.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SizedBox(
//         height: screenHeight(context),
//         child: Stack(
//           children: [
//             Positioned.fill(
//               child: Image.asset(AppAssets.bgImage, fit: BoxFit.cover),
//             ),
//             SafeArea(
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Image.asset(
//                       AppAssets.splashLogo,
//                       width: 160,
//                     ),
//                     const HeightGap(gap: 0.010),
//                     Image.asset(
//                       AppAssets.logoText,
//                       width: 180,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';

import 'package:Galleria/core/services/storage_service.dart';
import 'package:Galleria/modules/Authentication/screens/sign_up/Signup_screen.dart';
import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/widgets/custom_statusbar_screen.dart';
import '../../dashboard/views/dashboard_tab_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final  _storageService  = StorageService.instance;
  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(seconds: 3),
          () async {
        await _checkLoginStatus();
      },
    );
  }

  Future<void> _checkLoginStatus() async {
    final token = await _storageService.getString(StorageKeys.token);
    final isGuestUser = await _storageService.getBool(StorageKeys.isGuestUser);

    if (!mounted) return;
    if (token != null && token.trim().isNotEmpty) {
      NavigationService.pushAndRemoveUntil(
        const DashboardTabScreen(),
      );
      return;
    }

    if (isGuestUser == true) {
      NavigationService.pushAndRemoveUntil(const DashboardTabScreen(),);
      return;
    }

    NavigationService.pushAndRemoveUntil(const SignupScreen(),);
  }

  // Future<void> _checkLoginStatus() async {
  //   final token = await _storageService.getString(StorageKeys.token);
  //
  //   if (!mounted) return;
  //
  //   if (token == null || token.trim().isEmpty) {
  //     NavigationService.pushAndRemoveUntil(const SignupScreen(),);
  //   } else {
  //     NavigationService.pushAndRemoveUntil(const DashboardTabScreen(),);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox(
          height: screenHeight(context),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  AppAssets.bgImage,
                  fit: BoxFit.cover,
                ),
              ),
      
              SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AppAssets.splashLogo,
                        width: 160,
                      ),
      
                      const HeightGap(gap: 0.010),
      
                      Image.asset(
                        AppAssets.logoText,
                        width: 180,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}