import 'dart:async';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/widgets/custom_scaffold.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../../../../core/common/common_text.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/custom_text.dart';
import '../../provider/auth_provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key,this.email = ""});

  final String email;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();
  Timer? _timer;
  int _secondsRemaining = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsRemaining = 30;
    _canResend = false;
    setState(() {});

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining--;
        setState(() {});
      } else {
        _canResend = true;
        timer.cancel();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: Consumer<AuthProvider>(
        builder: (context, provider, _) {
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
                      horizontal: 20,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        top: 30,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 30,
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonText(
                                text: "Verify Your Account",
                                fontSize: 19,
                                fontFamily: AppFonts.timesNewRoman,
                              ),

                              const HeightGap(gap: 0.010),
                              CommonText(
                                text:
                                "Enter the 6-digit verification code sent to your registered email to continue securely.",
                                fontSize: 15,
                                color: themeBlack.withValues(alpha: 0.8),
                                fontFamily: AppFonts.timesNewRoman,
                              ),

                              const HeightGap(gap: 0.03),

                              InkWell(
                                onTap: () {
                                  NavigationService.pop();
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      AppAssets.edit,
                                      height: 20,
                                      width: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    CommonText(
                                      text: "Edit E-Mail",
                                      fontSize: 14,
                                      color: themeBlack,
                                      decoration:
                                      TextDecoration.underline,
                                      fontFamily: AppFonts.helvetica,
                                    ),
                                  ],
                                ),
                              ),

                              const HeightGap(gap: 0.020),

                              Pinput(
                                length: 6,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (value){
                                  otpController.text = value;
                                },
                                showCursor: true,
                                defaultPinTheme: _pinTheme(greyColor),
                                focusedPinTheme: _pinTheme(themeBlack),
                                submittedPinTheme: PinTheme(
                                  width: 48,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.circular(38),
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                              ),

                              const HeightGap(gap: 0.020),

                              Center(
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    text: 'Didn’t receive the code? ',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: themeBlack,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: AppFonts.helvetica,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: _canResend
                                            ? 'Resend'
                                            : 'Resend in $_secondsRemaining seconds',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                          fontFamily: AppFonts.helvetica,
                                          color: _canResend
                                              ? Colors.blue
                                              : themeBlack,
                                          decoration: _canResend
                                              ? TextDecoration.underline
                                              : TextDecoration.none,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = _canResend
                                              ? () {
                                            debugPrint(
                                              "OTP Resent",
                                            );

                                            _startTimer();

                                          }
                                              : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              if (!isKeyboardOpen)
                                const Spacer(),

                              AppButton(
                                text: provider.isOtpLoading ? "Verifying..." : "Verify OTP",
                                height: 40,
                                onTap: provider.isOtpLoading ? null : () async {
                                  if (otpController.text.length != 6) {
                                    ToastUtil.showToast("Enter valid 6-digit OTP");
                                  }else{
                                    await provider.otpVerifyApi(widget.email,otpController.text.trim());
                                  }

                                },
                              ),

                              const SizedBox(height: 10),

                              Center(
                                child: CustomSpanText(
                                  textAlign: TextAlign.center,
                                  "By continuing, you agree to our <b>Terms & Privacy Policy.</b>",
                                  color: themeBlack,
                                  boldColor: themeBlack,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  boldFontWeight: FontWeight.w700,
                                  boldDecoration:
                                  TextDecoration.underline,
                                  maxLines: 1,
                                  onBoldTap: () {},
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
        },
      ),
    );
  }

  PinTheme _pinTheme(Color borderColor) {
    return PinTheme(
      width: 48,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(38),
        border: Border.all(
          color: borderColor,
        ),
      ),
    );
  }
}