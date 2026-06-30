import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/common/common_text.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/launcher/app_launcher.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../provider/auth_provider.dart';
import '../sign_up/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    runAfterBuild(() async {
      await auth.clearControllers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: appWhite,
      bottomNavigationBar: _bottomBar(auth),
      body: SizedBox(
        height: screenHeight(context),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(AppAssets.bgImage, fit: BoxFit.cover),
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
                                    builder: (_) => const AppLauncher(),
                                  ),
                                );
                              }
                            },
                            child: CommonText(
                              text: "Skip",
                              fontSize: 16,
                              decoration: TextDecoration.underline,
                            )),
                      ),
                      const HeightGap(gap: 0.030),
                      Center(
                          child:
                              Image.asset(AppAssets.loginImage, height: 210)),
                      const HeightGap(gap: 0.030),
                      CommonText(
                        text: "Welcome to Smart Auctions",
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        fontFamily: AppFonts.timesNewRoman,
                      ),
                      const HeightGap(gap: 0.0030),
                      CommonText(
                        text:
                            "Sign in or create an account to explore live auctions, place bids, and win securely.",
                        fontSize: 16,
                        color: greyColor,
                        fontWeight: FontWeight.w400,
                        fontFamily: AppFonts.helvetica,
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
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
              AppButton(
                text: auth.loginLoader ? "Please wait..." : "Continue",
                height: 40,
                onTap: auth.loginLoader
                    ? null
                    : () {
                        if (auth.emailController.text.isEmpty) {
                          showSnackBar("Please enter your email", context);
                          return;
                        }

                        auth.loginApi(context);
                      },
              ),
              const SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  text: 'Don’t have any account? ',
                  style: const TextStyle(fontSize: 12, color: themeBlack,fontFamily: AppFonts.helvetica),
                  children: [
                    TextSpan(
                      text: 'SignUp',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        color: themeBlack,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          replaceScreen(context, SignupScreen());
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
