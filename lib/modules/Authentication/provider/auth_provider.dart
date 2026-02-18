import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/common/navigation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    checkLogin();
  }

  // Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  // Loaders
  bool loginLoader = false;
  bool signupLoader = false;

  // State
  bool alreadyLogin = false;
  bool isGuest = false;

  // ---------------- SETTERS ----------------

  setLoginLoader(bool value) {
    loginLoader = value;
    notifyListeners();
  }

  setSignupLoader(bool value) {
    signupLoader = value;
    notifyListeners();
  }

  clearControllers() {
    nameController.clear();
    emailController.clear();
    notifyListeners();
  }

  // ---------------- LOGIN ----------------
  Future<void> login(BuildContext context) async {
    setLoginLoader(true);

    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString("name", nameController.text.trim());
    await prefs.setBool("is_guest", false);

    alreadyLogin = true;
    isGuest = false;

    clearControllers();
    setLoginLoader(false);

    if (context.mounted) {
      // changeScreen(context, const HomePage());
    }
  }

  // ---------------- SIGNUP ----------------
  Future<void> signup(BuildContext context) async {
    setSignupLoader(true);

    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString("name", nameController.text.trim());
    await prefs.setString("email", emailController.text.trim());
    await prefs.setBool("is_guest", false);

    alreadyLogin = true;
    isGuest = false;

    clearControllers();
    setSignupLoader(false);

    if (context.mounted) {
      // changeScreen(context, const HomePage());
    }
  }

  // ---------------- SKIP ----------------
  Future<void> skipLogin(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setBool("is_guest", true);

    alreadyLogin = true;
    isGuest = true;

    if (context.mounted) {
      // changeScreen(context, const HomePage());
    }

    notifyListeners();
  }

  // ---------------- CHECK LOGIN ----------------
  Future<void> checkLogin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    alreadyLogin = prefs.containsKey("name");
    isGuest = prefs.getBool("is_guest") ?? false;

    notifyListeners();
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    alreadyLogin = false;
    isGuest = false;

    if (context.mounted) {
      // changeScreen(context, const AuthPage());
    }

    notifyListeners();
  }
}
