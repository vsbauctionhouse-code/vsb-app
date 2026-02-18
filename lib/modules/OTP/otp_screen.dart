import 'dart:async';

import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import '../../core/common/dimensions.dart';
import '../../core/widgets/custom_buttons.dart';
import '../home/home_screen/page/Home_screen.dart';
import '../sign_up/Signup_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {

  late Timer _timer;
  int _secondsRemaining = 30;
  bool _canResend = false;

  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _secondsRemaining = 30;
    _canResend = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() {
          _canResend = true;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        bottomNavigationBar: _bottomBar(),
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
                                MaterialPageRoute(builder: (_) => const SignupScreen()),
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
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          showCursor: true,
                          defaultPinTheme: PinTheme(
                            width: 48,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(38),
                              border: Border.all(color: Colors.grey),
                            ),
                          ),
                          focusedPinTheme: PinTheme(
                            width: 48,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(38),
                              border: Border.all(color: Colors.black),
                            ),
                          ),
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

  Widget _bottomBar() {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.only(left: 12,right: 12, bottom: 10),
          decoration: BoxDecoration(
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                text: "Verify OTP",
                textColor: Colors.white,
                height: 40,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  text: 'By continuing, you agree to our ',
                  style: const TextStyle(fontSize: 12, color: Colors.black),
                  children: [
                    TextSpan(
                      text: 'Terms & Privacy Policy.',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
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
