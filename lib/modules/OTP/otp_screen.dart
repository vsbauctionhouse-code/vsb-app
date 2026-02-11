import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

import '../home/home screen/page/Home_screen.dart';
import '../sign up/Signup_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {

  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                AppAssets.bgImage,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.65),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 30),
                child: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          "Verify Your Account",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              fontFamily:AppFonts.timesNewRoman
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Enter the 6-digit verification code sent to your registered email to continue securely.",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        const SizedBox(height: 10),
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
                              children: const [
                                Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  "Edit E-Mail",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Pinput(
                          length: 6,
                          controller: _otpController,
                          keyboardType: TextInputType.number,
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
                          margin: EdgeInsets.only(
                              top: 10),
                          child:  RichText(text: TextSpan(
                            text: 'Didn’t receive the code? ',style: const TextStyle(fontSize: 10,color: Colors.black),
                            children:  <TextSpan>[
                              TextSpan(text: ' Resend in 30 seconds.',style:const  TextStyle(fontSize: 12,color: Colors.black,fontWeight: FontWeight.bold),
                                  recognizer:TapGestureRecognizer()..onTap= (){
                                    // Navigator.pushReplacement(
                                    //   context,
                                    //   MaterialPageRoute(builder: (_) => const HomeScreen()),
                                    // );
                                  }  ),
                            ],
                          ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        /// Sign Up Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const HomeScreen()),
                              );

                              print("OTP Verified: ${_otpController.text}");
                            },

                            style: ElevatedButton.styleFrom(backgroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Verify OTP",
                              style: TextStyle(fontSize: 16,color: Colors.white,fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        Container(
                          alignment: Alignment.center,
                          margin: EdgeInsets.only(
                              top: 10),
                          child:  RichText(text: TextSpan(
                            text: 'By continuing, you agree to our ',style: const TextStyle(fontSize: 10,color: Colors.black),
                            children:  <TextSpan>[
                              TextSpan(text: 'Terms & Privacy Policy.',style:const  TextStyle(fontSize: 12,color: Colors.black,fontWeight: FontWeight.bold),
                                  recognizer:TapGestureRecognizer()..onTap= (){
                                    // Navigator.pushReplacement(
                                    //   context,
                                    //   MaterialPageRoute(builder: (_) => const HomeScreen()),
                                    // );
                                  }  ),
                            ],
                          ),
                          ),
                        ),
                      ]
                  ),),),),
          ],
        )
    );
  }
}
