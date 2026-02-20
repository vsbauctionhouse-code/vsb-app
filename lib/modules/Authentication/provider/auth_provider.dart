import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/Launcher/app_launcher.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../OTP/otp_screen.dart';
import '../../home/home_screen/page/Home_screen.dart';
import '../../login/login_screen.dart';


class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    checkAuthState();
  }

  // ---------------- CONTROLLERS ----------------
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  // ---------------- LOADERS ----------------
  bool signupLoader = false;
  bool loginLoader = false;
  bool otpLoader = false;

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

  // ---------------- AUTH STATE ----------------
  bool isSignedUp = false;
  bool isLoggedIn = false;
  bool isOtpVerified = false;

  // ---------------- SIGNUP ----------------
  Future<void> signupApi(BuildContext context) async {
    setSignupLoader(true);

    await callPostJsonApi(
      ApiConstants.signup,
      context,
      {
        "email": emailController.text.trim(),
        "fullName": nameController.text.trim(), // ✅ fixed key
      },
      onSuccess: (res) async {
        if (res['code'] == 201) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("is_signed_up", true);

          nameController.clear();
          emailController.clear();

          if (context.mounted) {
            changeScreen(context, const OtpScreen());
          }
        } else {
          showSnackBar(res['message'], context);
        }
      },
    );

    setSignupLoader(false);
  }

  // ---------------- LOGIN ----------------
  Future<void> loginApi(BuildContext context) async {
    setLoginLoader(true);

    await callPostJsonApi(
      ApiConstants.login,
      context,
      {
        "email": emailController.text.trim(),
      },
      onSuccess: (res) async {
        if (res['code'] == 200 || res['code'] == 201) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("user_email", emailController.text.trim());

          emailController.clear();

          if (context.mounted) {
            changeScreen(context, const OtpScreen());
          }
        } else {
          showSnackBar(res['message'], context);
        }
      },
    );

    setLoginLoader(false);
  }

  // ---------------- OTP VERIFY ----------------
  Future<void> otpVerifyApi(BuildContext context) async {
    setOtpLoader(true);

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("user_email");

    await callPostJsonApi(
      ApiConstants.otpVerify,
      context,
      {
        "email": email, // ✅ required
        "otp": otpController.text.trim(),
      },
      onSuccess: (res) async {
        if (res['code'] == 200 || res['code'] == 201) {
          await prefs.setBool("is_otp_verified", true);

          otpController.clear();

          if (context.mounted) {
            changeScreen(context, const HomeScreen());
          }
        } else {
          showSnackBar(res['message'], context);
        }
      },
    );

    setOtpLoader(false);
  }

  // ---------------- CHECK AUTH STATE ----------------
  Future<void> checkAuthState() async {
    final prefs = await SharedPreferences.getInstance();

    isSignedUp = prefs.getBool("is_signed_up") ?? false;
    isLoggedIn = prefs.getString("token") != null;
    isOtpVerified = prefs.getBool("is_otp_verified") ?? false;

    notifyListeners();
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (context.mounted) {
      changeScreen(context, const AppLauncher());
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
