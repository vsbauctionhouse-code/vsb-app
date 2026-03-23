import 'dart:async';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../provider/auth_provider.dart';
import '../login/login_screen.dart';
import '../sign_up/Signup_screen.dart';

class OtpScreen extends StatefulWidget {
  final bool isFromLogin;

  const OtpScreen({super.key,required this.isFromLogin});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  Timer? _timer;
  int _secondsRemaining = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().otpController.clear();
    });
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    context.read<AuthProvider>().otpController.clear();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = 30;
      _canResend = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }



  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        bottomNavigationBar: _bottomBar(auth),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              AppAssets.bgImage,
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 30,left: 20,right: 20),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 120),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Verify Your Account",
                          style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w400,),),

                        const HeightGap(gap: 0.010),

                        Text(
                          "Enter the 6-digit verification code sent to your registered email to continue securely.",
                          style: TextStyle(
                            color: Colors.grey,fontSize: 16,fontWeight: FontWeight.w400,
                          ),
                        ),

                        const HeightGap(gap: 0.020),
                        Container(
                          alignment: Alignment.topLeft,
                          margin: const EdgeInsets.only(top: 10),
                          child: InkWell(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>LoginScreen(),
                                ),
                                // MaterialPageRoute(
                                //   builder: (_) => widget.isFromLogin
                                //       ? const LoginScreen()
                                //       : const SignupScreen(),
                                // ),
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children:  [
                                Image.asset(
                                 AppAssets.edit,
                                  height: 20,width: 20,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "Edit E-Mail",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const HeightGap(gap: 0.020),
                        Pinput(
                          length: 6,
                          controller: auth.otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          showCursor: true,
                          defaultPinTheme: _pinTheme(Colors.grey),
                          focusedPinTheme: _pinTheme(Colors.black),
                          submittedPinTheme: PinTheme(
                            width: 48,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(38),
                              color: Colors.grey.shade200,
                            ),
                          ),
                        ),

                        Container(
                          alignment: Alignment.center,
                          margin: const EdgeInsets.only(top: 10),
                          child: RichText(
                            text: TextSpan(
                              text: 'Didn’t receive the code? ',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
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
                                    color: _canResend ? Colors.blue : Colors.black,
                                    decoration:
                                    _canResend ? TextDecoration.underline : TextDecoration.none,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = _canResend
                                        ? () {
                                      debugPrint("OTP Resent");

                                      _startResendTimer(); // restart timer
                                    }
                                        : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]
                  ),),

              ),),
          ],
        )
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
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                text: auth.otpLoader ? "Verifying..." : "Verify OTP",
                height: 40,
                onTap: auth.otpLoader
                    ? null
                    : () {
                  if (auth.otpController.text.length != 6) {
                    showSnackBar("Enter valid 6-digit OTP", context);
                    return;
                  }
                  auth.otpVerifyApi(context);
                },
              ),

              const SizedBox(height: 10),


              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(fontSize: 12, color: Colors.black),
                  children: [
                    TextSpan(
                      text: "By continuing, you agree to our ",
                    ),
                    TextSpan(
                      text: "Terms & ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    TextSpan(
                      text: "Privacy Policy.",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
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

  PinTheme _pinTheme(Color borderColor) => PinTheme(
    width: 48,
    height: 56,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(38),
      border: Border.all(color: borderColor),
    ),
  );
}
