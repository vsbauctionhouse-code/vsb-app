import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/Launcher/app_launcher.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../home/home_screen/page/Home_screen.dart';
import '../screens/OTP/otp_screen.dart';


class AuthProvider extends ChangeNotifier {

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

  // ---------------- SIGNUP ----------------
  Future<void> signupApi(BuildContext context) async {
    setSignupLoader(true);

    await callPostJsonApi(
      ApiConstants.signup,
      context,
      {
        "email": emailController.text.trim(),
        "fullName": nameController.text.trim(),
      },
      onSuccess: (res) async {

        if (res['code'] == 201) {

          final prefs = await SharedPreferences.getInstance();

          await prefs.setBool(PrefKeys.isSignedUp, true);
          await prefs.remove(PrefKeys.isGuestUser); // ✅ remove guest
          await prefs.setString("user_email", emailController.text.trim());

          nameController.clear();
          emailController.clear();

          if (context.mounted) {
            changeScreen(context, const OtpScreen());
          }

        } else {
          showSnackBar(res['message'] ?? "Signup failed", context);
        }
      },

      onError: (error) {
        showSnackBar(error.toString(), context);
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

          await prefs.setBool(PrefKeys.isSignedUp, true);
          await prefs.remove(PrefKeys.isGuestUser); // ✅ remove guest
          await prefs.setString("user_email", emailController.text.trim());

          emailController.clear();

          if (context.mounted) {
            changeScreen(context, const OtpScreen());
          }

        } else {
          showSnackBar(res['message'] ?? "Login failed", context);
        }
      },

      onError: (error) {
        showSnackBar(error.toString(), context);
      },
    );

    setLoginLoader(false);
  }

  // ---------------- OTP VERIFY ----------------
  Future<void> otpVerifyApi(BuildContext context) async {
    setOtpLoader(true);

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("user_email");

    if (email == null) {
      showSnackBar("Session expired. Please login again.",context);
      setOtpLoader(false);
      return;
    }

    await callPostJsonApi(
      ApiConstants.otpVerify,
      context,
      {
        "email": email,
        "otp": otpController.text.trim(),
      },
      onSuccess: (res) async {

        if (res['code'] == 200 || res['code'] == 201) {

          final token = res['data']?['token'];

          if (token == null || token.toString().isEmpty) {
            showSnackBar("Token not received from server", context);
            return;
          }

          await prefs.setString(PrefKeys.token, token);
          await prefs.setBool(PrefKeys.isOtpVerified, true);
          await prefs.remove("user_email");

          otpController.clear();

          if (context.mounted) {
            changeScreen(context, const HomeScreen());
          }

        } else {
          showSnackBar(res['message'] ?? "OTP verification failed", context);
        }
      },

      onError: (error) {
        showSnackBar(error.toString(), context);
      },
    );

    setOtpLoader(false);
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(PrefKeys.token);
    await prefs.remove(PrefKeys.isOtpVerified);
    await prefs.remove(PrefKeys.isSignedUp);
    await prefs.remove(PrefKeys.isGuestUser); // ✅ add this

    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppLauncher()),
            (route) => false,
      );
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
