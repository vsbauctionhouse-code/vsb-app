import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/widgets/custom_scaffold.dart';
import 'package:Galleria/core/widgets/custom_text.dart';
import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/common_text.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/services/storage_service.dart';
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
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final  storageService  = StorageService.instance;

    return ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: Consumer<AuthProvider>(

        builder: (context,provider,_) {
          return CustomScaffold(
            isAppBarAllowed: false,
            backgroundColor: appWhite,
            backgroundImage: AppAssets.bgImage,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child:
                                TextButton(
                                  onPressed: () async {
                                  StorageService.instance.setBool(StorageKeys.isGuestUser, true);
                                    if (!mounted) return;
                                    NavigationService.pushAndRemoveUntil(DashboardTabScreen());
                                  },
                                  child: CommonText(
                                    text: "Skip",
                                    fontSize: 16,

                                    decoration: TextDecoration.underline,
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
                                controller: emailController,
                                prefixIcon: textFieldPrefix(
                                  icon: Image.asset(
                                    AppAssets.smsColored,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 20),
                              if (keyboardHeight == 0)
                                const Spacer(),

                              AppButton(
                                text: provider.isLoginLoading ? "Please wait..." : "Continue",
                                height: 40,
                                onTap: provider.isLoginLoading ? null : () async{
                                  if (emailController.text.isEmpty) {
                                    ToastUtil.showToast('Please enter your email');
                                    return;
                                  }

                                  await provider.loginApi(emailController.text.trim());
                                },
                              ),

                              HeightGap(gap: 0.01),

                              Center(
                                child: CustomSpanText(
                                  textAlign: TextAlign.center,
                                  "Don’t have any account? <b>SignUp</b>",
                                  color: themeBlack,
                                  boldColor: themeBlack,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  boldFontWeight: FontWeight.w700,
                                  boldDecoration:
                                  TextDecoration.underline,
                                  maxLines: 1,
                                  onBoldTap: () {
                                    NavigationService.pushAndRemoveUntil(SignupScreen(),);
                                  },
                                ),
                              ),

                              HeightGap(gap: 0.015),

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
      ),
    );
  }
}