import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/Launcher/app_launcher.dart';
import '../../core/common/dimensions.dart';
import '../../core/common/toaster.dart';
import '../../core/constant/app_assets.dart';
import '../../core/widgets/custom_buttons.dart';
import '../../core/widgets/customtext_fields.dart';
import '../Authentication/provider/auth_provider.dart';
import '../OTP/otp_screen.dart';
import '../home/home_screen/page/Home_screen.dart';
import '../login/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {

  final ScrollController _scrollController = ScrollController();

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => _scrollToField(_emailFocus));
    _nameFocus.addListener(() => _scrollToField(_nameFocus));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _emailFocus.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _scrollToField(FocusNode focusNode) {
    if (focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 200), () {
        Scrollable.ensureVisible(
          focusNode.context!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: 0.3,
        );
      });
    }
  }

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
                  controller: _scrollController,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: TextButton(
                            onPressed: () async {
                              final prefs =
                              await SharedPreferences.getInstance();
                              await prefs.setBool(PrefKeys.isSignedUp, false);

                              if (context.mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AppLauncher()),
                                );
                              }
                            },
                            // onPressed: () {
                            //   Navigator.pushReplacement(context,
                            //     MaterialPageRoute(builder: (_) => const HomeScreen()),
                            //   );
                            //   },
                            child: const Text("Skip",
                              style: TextStyle(
                                fontFamily: 'regular',
                                color: Colors.black,fontWeight: FontWeight.w400, fontSize: 16,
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
                            fontSize: 20, fontFamily: 'regular',
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const HeightGap(gap: 0.0020),

                        Text(
                          "Sign in or create an account to explore live auctions, place bids, and win securely.",
                          style: TextStyle(
                            color: Colors.grey, fontSize: 16,fontWeight: FontWeight.w400),
                        ),

                        const HeightGap(gap: 0.030),

                        CustomTextField(
                          label: "E-mail",
                          hintText: "Enter email address",
                          controller: auth.emailController,
                          focusNode: _emailFocus,
                          isRequired: true,
                          prefixIcon: textFieldPrefix(
                            icon: Image.asset(
                              AppAssets.smsColored,
                              fit: BoxFit.contain,
                            ),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const HeightGap(gap: 0.020),

                        CustomTextField(
                          label: "Full Name",
                          hintText: "Enter full name",
                          controller: auth.nameController,
                          focusNode: _nameFocus,
                          isRequired: true,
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
                text: auth.signupLoader ? "Please wait..." : "Continue",
                height: 40,
                onTap: auth.signupLoader
                    ? null
                    : () {
                  if (auth.emailController.text.isEmpty ||
                      auth.nameController.text.isEmpty) {
                    showSnackBar(
                        "Please fill all required fields", context);
                    return;
                  }

                  auth.signupApi(context);
                },
              ),

              const SizedBox(height: 10),

              /// 🔹 Login
              RichText(
                text: TextSpan(
                  text: 'Already have an account? ',
                  style:
                  const TextStyle(fontSize: 12, color: Colors.black),
                  children: [
                    TextSpan(
                      text: 'Login',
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
                                builder: (_) => const LoginScreen()),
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


