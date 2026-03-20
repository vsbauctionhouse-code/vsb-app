import 'package:Galleria/modules/home/home_screen/page/Home_screen.dart';
import 'package:Galleria/modules/splash/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../modules/Authentication/provider/auth_provider.dart';
import '../../modules/Authentication/screens/OTP/otp_screen.dart';
import '../../modules/Authentication/screens/login/login_screen.dart';
import '../../modules/Authentication/screens/sign_up/Signup_screen.dart';
import '../../notification_service/notification_service.dart';

class AppLauncher extends StatefulWidget {
  const AppLauncher({super.key});

  @override
  State<AppLauncher> createState() => _AppLauncherState();
}

class _AppLauncherState extends State<AppLauncher> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _decideFlow();
  }


  Future<void> _decideFlow() async {
    // Splash delay

    // await NotificationService().init();
    final authProvider = context.read<AuthProvider>(); // firebase notification
    await NotificationService().init(authProvider); // firebase notification

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted || _navigated) return;

    final prefs = await SharedPreferences.getInstance();

    final String? token = prefs.getString(PrefKeys.token);
    final bool isSignedUp = prefs.getBool(PrefKeys.isSignedUp) ?? false;
    final bool isOtpVerified = prefs.getBool(PrefKeys.isOtpVerified) ?? false;
    final bool isGuestUser = prefs.getBool(PrefKeys.isGuestUser) ?? false;

    debugPrint(""" AppLauncher State: token: $token
    isSignedUp: $isSignedUp isOtpVerified: $isOtpVerified """);

    if (!mounted) return;

    /// 1️⃣ Guest user → Home
    if (isGuestUser) {
      _go(const HomeScreen());
      return;
    }

    /// 2️⃣ Not signed up
    if (!isSignedUp) {
      _go(const SignupScreen());
      return;
    }

    /// 3️⃣ Signed up but not logged in
    if (token == null || token.isEmpty) {
      _go(const LoginScreen());
      return;
    }

    /// 4️⃣ Logged in but OTP not verified
    if (!isOtpVerified) {
      _go(const OtpScreen(isFromLogin: true));
      return;
    }

    /// 5️⃣ Everything done
    _go(const HomeScreen());
  }

  void _go(Widget page) {
    if (_navigated || !mounted) return;
    _navigated = true;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

class PrefKeys {
  static const String token = "token";
  static const String isSignedUp = "is_signed_up";
  static const String isOtpVerified = "is_otp_verified";
  static const String isGuestUser = "is_guest_user"; // to remove guest
}