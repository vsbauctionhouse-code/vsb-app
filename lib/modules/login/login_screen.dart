import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/Launcher/app_launcher.dart';
import '../../core/common/dimensions.dart';
import '../../core/common/toaster.dart';
import '../../core/widgets/custom_buttons.dart';
import '../../core/widgets/customtext_fields.dart';
import '../Authentication/provider/auth_provider.dart';
import '../OTP/otp_screen.dart';
import '../home/home_screen/page/Home_screen.dart';
import '../sign_up/Signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  // final nameController = TextEditingController();

  @override
  Widget build(BuildContext context) {

    final auth = context.watch<AuthProvider>();
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        bottomNavigationBar: _bottomBar(auth),
        body: Stack(
          children: [
            Image.asset(
              AppAssets.bgImage,
              fit: BoxFit.cover,
            ),
           SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Align(
                        alignment: Alignment.topRight,
                        child: TextButton(
                          onPressed: () async {
                            final prefs =
                            await SharedPreferences.getInstance();
                            await prefs.clear();

                            if (context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AppLauncher()),
                              );
                            }
                          },
                          child: const Text(
                            "Skip",
                            style: TextStyle(
                              fontFamily: 'regular',
                              color: Colors.black,fontWeight: FontWeight.w400,
                              fontSize: 16,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),

                      const HeightGap(gap: 0.030),

                      Center(
                        child: Image.asset(
                          AppAssets.loginImage,
                          height: 210,
                        ),
                      ),

                      const HeightGap(gap: 0.030),

                      Text(
                        "Welcome to Smart Auctions",
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: 'regular',
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const HeightGap(gap: 0.0020),

                      Text(
                        "Sign in or create an account to explore live auctions, place bids, and win securely.",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const HeightGap(gap: 0.030),

                      CustomTextField(
                        label: "E-mail",
                        hintText: "Enter email address",
                        isRequired: false,
                        controller: auth.emailController,
                        prefixIcon: textFieldPrefix(
                          icon: Image.asset(
                            AppAssets.smsColored,
                            fit: BoxFit.contain,
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const HeightGap(gap: 0.1),

                      ]
                ),),),),
          ],
        )
    );
  }
  /// 🔹 Bottom Bar
  Widget _bottomBar(AuthProvider auth) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// 🔹 Continue Button
              AppButton(
                text: auth.loginLoader ? "Please wait..." : "Continue",
                height: 40,
                onTap: auth.loginLoader
                    ? null
                    : () {
                  if (auth.emailController.text.isEmpty) {
                    showSnackBar(
                        "Please enter your email", context);
                    return;
                  }

                  auth.loginApi(context);
                },
              ),

              const SizedBox(height: 10),

              /// 🔹 Signup Link
              RichText(
                text: TextSpan(
                  text: 'Don’t have any account? ',
                  style:
                  const TextStyle(fontSize: 12, color: Colors.black),
                  children: [
                    TextSpan(
                      text: 'SignUp',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        color: Colors.black,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignupScreen()),
                          );
                        },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
