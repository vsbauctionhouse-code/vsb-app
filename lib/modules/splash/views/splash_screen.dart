import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/app_assets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        height: screenHeight(context),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(AppAssets.bgImage, fit: BoxFit.cover),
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
    );
  }
}
