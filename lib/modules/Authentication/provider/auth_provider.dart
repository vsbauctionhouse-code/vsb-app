import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_service.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../../core/launcher/app_launcher.dart';
import '../../home/home_screen/page/home_screen.dart';
import '../screens/otp/otp_screen.dart';

class AuthProvider extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool signupLoader = false;
  bool loginLoader = false;
  bool otpLoader = false;

  String _fcmToken = "";
  String get fcmToken => _fcmToken;

  set fcmToken(value) {
    _fcmToken = value;
    notifyListeners();
  }

  void setSignupLoader(bool value) {
    signupLoader = value;
    notifyListeners();
  }

  void setLoginLoader(bool value) {
    loginLoader = value;
    notifyListeners();
  }

  void setOtpLoader(bool value) {
    otpLoader = value;
    notifyListeners();
  }

  Future<void> signupApi(BuildContext context) async {
    setSignupLoader(true);

    try {
      final res = await ApiClient().postJson(
        ApiConstants.signup,
        {
          "email": emailController.text.trim(),
          "fullName": nameController.text.trim(),
        },
      );

      if (res['code'] == 201) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setBool(PrefKeys.isSignedUp, true);
        await prefs.remove(PrefKeys.isGuestUser);
        await prefs.setString("user_email", emailController.text.trim());

        // nameController.clear();
        // emailController.clear();

        if (context.mounted) {
          changeScreen(context, const OtpScreen(isFromLogin: false));
        }
      } else {
        showSnackBar(res['message'] ?? "Signup failed", context);
      }
    } catch (e) {
      showSnackBar(e.toString(), context);
    }

    setSignupLoader(false);
  }

  Future<void> clearControllers() async {
    otpController.clear();
    emailController.clear();
    nameController.clear();
    notifyListeners();
  }

  Future<void> loginApi(BuildContext context) async {
    setLoginLoader(true);

    try {
      final res = await ApiClient().postJson(
        ApiConstants.login,
        {
          "email": emailController.text.trim(),
        },
      );

      if (res['code'] == 200 || res['code'] == 201) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setBool(PrefKeys.isSignedUp, true);
        await prefs.remove(PrefKeys.isGuestUser);
        await prefs.setString("user_email", emailController.text.trim());

        // emailController.clear();

        if (context.mounted) {
          changeScreen(context, const OtpScreen(isFromLogin: true));
        }
      } else {
        showSnackBar(res['message'] ?? "Login failed", context);
      }
    } catch (e) {
      showSnackBar(e.toString(), context);
    }

    setLoginLoader(false);
  }

  Future<void> otpVerifyApi(BuildContext context) async {
    setOtpLoader(true);

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("user_email");

    if (email == null) {
      showSnackBar("Session expired. Please login again.", context);
      setOtpLoader(false);
      return;
    }

    try {
      final res = await ApiClient().postJson(
        ApiConstants.otpVerify,
        {
          "email": email,
          "otp": otpController.text.trim(),
          "fcmToken": _fcmToken,
        },
      );

      if (res['code'] == 200 || res['code'] == 201) {
        final token = res['data']?['token'];

        if (token == null || token.toString().isEmpty) {
          showSnackBar("Token not received from server", context);
          return;
        }

        await prefs.setString(PrefKeys.token, token);
        await prefs.setBool(PrefKeys.isOtpVerified, true);
        await prefs.remove("user_email");

        try {
          String? fcmToken = await FirebaseMessaging.instance.getToken();

          if (fcmToken != null) {
            await sendFcmTokenToServer(fcmToken);
          }
        } catch (e) {
          debugPrint("FCM Error: $e");
        }

        otpController.clear();

        if (context.mounted) {
          clearAndNavigate(context, const DashboardTabScreen());
        }
      } else {
        showSnackBar(res['message'] ?? "OTP verification failed", context);
      }
    } catch (e) {
      showSnackBar(e.toString(), context);
    }

    setOtpLoader(false);
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(PrefKeys.token);
    await prefs.remove(PrefKeys.isOtpVerified);
    await prefs.remove(PrefKeys.isSignedUp);
    await prefs.remove(PrefKeys.isGuestUser);

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppLauncher()),
        (route) => false,
      );
    }
  }

  Future<void> sendFcmTokenToServer(String token) async {
    try {
      await ApiClient().postJson(
        ApiConstants.saveFcmToken,
        {
          "fcmToken": token,
        },
      );

      debugPrint("FCM token saved");
    } catch (e) {
      debugPrint(" Failed to save FCM token: $e");
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    otpController.dispose();
    super.dispose();
  }
}
