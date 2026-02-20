import 'package:flutter/material.dart';
import 'dart:async';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/app_assets.dart';
import '../../sign_up/Signup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override

  // void initState() {
  //   super.initState();
  //
  //   // Delay for splash
  //   Timer(const Duration(seconds: 2), () {
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(builder: (_) => const SignupScreen()),
  //     );
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Image.asset(
            AppAssets.bgImage,
            fit: BoxFit.cover,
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
    );
  }
}
