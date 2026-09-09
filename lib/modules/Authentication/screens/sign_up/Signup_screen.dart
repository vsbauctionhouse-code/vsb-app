import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/storage_service.dart';
import 'package:Galleria/core/widgets/custom_scaffold.dart';
import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/common_text.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/custom_text.dart';
import '../../../../core/widgets/customtext_fields.dart';
import 'package:Galleria/modules/Authentication/provider/auth_provider.dart';
import '../login/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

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
    return Consumer<AuthProvider>(
      builder: (context,provider,_) {
        return CustomScaffold(
          isAppBarAllowed: false,
          backgroundColor: appWhite,
          backgroundImage: AppAssets.bgImage,

          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

                final isKeyboardOpen = keyboardHeight > 0;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                  ),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: TextButton(
                                onPressed: () async {
                                  // final prefs = await SharedPreferences.getInstance();
                                  // await prefs.setBool(PrefKeys.isGuestUser,true,);
                             StorageService.instance.setBool(StorageKeys.isGuestUser, true);
                                  if (!mounted) return;
                                  NavigationService.pushAndRemoveUntil(DashboardTabScreen());
                                },
                                child: CommonText(
                                  text: "Skip",
                                  fontSize: 16,
                                  decoration:
                                  TextDecoration.underline,
                                ),
                              ),
                            ),

                            const HeightGap(gap: 0.030),

                            Center(
                              child: Image.asset(AppAssets.loginImage, height: 210,),
                            ),

                            const HeightGap(gap: 0.030),

                            CommonText(
                              text:
                              "Welcome to Smart Auctions",
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              fontFamily:
                              AppFonts.timesNewRoman,
                            ),

                            const HeightGap(gap: 0.0030),

                            CommonText(
                              text:
                              "Sign in or create an account to explore live auctions, place bids, and win securely.",
                              fontSize: 16,
                              color: greyColor,
                              fontWeight: FontWeight.w400,
                              fontFamily:
                              AppFonts.helvetica,
                            ),

                            const HeightGap(gap: 0.030),

                            CustomTextField(
                              label: "E-mail",
                              hintText:
                              "Enter email address",
                              controller: emailController,
                              focusNode: _emailFocus,
                              isRequired: true,
                              prefixIcon: textFieldPrefix(
                                icon: Image.asset(
                                  AppAssets.smsColored,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              keyboardType:
                              TextInputType.emailAddress,
                            ),

                            const HeightGap(gap: 0.020),

                            CustomTextField(
                              label: "Full Name",
                              hintText: "Enter full name",
                              controller: nameController,
                              focusNode: _nameFocus,
                              isRequired: true,
                            ),

                            const SizedBox(height: 20),

                            if (!isKeyboardOpen)
                              const Spacer(),

                            AppButton(
                              text: provider.isSignUpLoading
                                  ? "Please wait..."
                                  : "Continue",
                              height: 40,
                              onTap: provider.isSignUpLoading
                                  ? null
                                  : () async{
                                if (emailController.text.isEmpty || nameController.text.isEmpty) {
                                  ToastUtil.showToast('Please fill all required fields');
                                }else{
                                  await provider.signupApi(emailController.text.trim(),nameController.text.trim());
                                }
                              },
                            ),

                            const SizedBox(height: 10),

                            Center(
                              child: CustomSpanText(
                                textAlign:
                                TextAlign.center,
                                "Already have an account? <b>Login</b>",
                                color: themeBlack,
                                boldColor: themeBlack,
                                fontSize: 13,
                                fontWeight:
                                FontWeight.w400,
                                boldFontWeight:
                                FontWeight.w700,
                                boldDecoration:
                                TextDecoration.underline,
                                maxLines: 1,
                                onBoldTap: () {
                                  NavigationService
                                      .pushAndRemoveUntil(
                                    LoginScreen(),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 15),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      }
    );
  }
}
