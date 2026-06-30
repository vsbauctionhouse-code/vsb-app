import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:Galleria/modules/home/home_screen/page/home_screen.dart';
import 'package:Galleria/modules/splash/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../modules/authentication/provider/auth_provider.dart';
import '../../modules/authentication/screens/otp/otp_screen.dart';
import '../../modules/authentication/screens/login/login_screen.dart';
import '../../modules/authentication/screens/sign_up/signup_screen.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _decideFlow());
  }


  Future<void> _decideFlow() async {

    final authProvider = context.read<AuthProvider>();
    await NotificationService().init(authProvider);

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

    if (isGuestUser) {
      _go(const DashboardTabScreen());
      return;
    }


    if (!isSignedUp) {
      _go(const SignupScreen());
      return;
    }

    if (token == null || token.isEmpty) {
      _go(const LoginScreen());
      return;
    }

    if (!isOtpVerified) {
      _go(const OtpScreen(isFromLogin: true));
      return;
    }

    _go(const DashboardTabScreen());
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
  static const String isGuestUser = "is_guest_user";
}