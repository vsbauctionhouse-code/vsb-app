import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/customtext_fields.dart';
import '../OTP/otp_screen.dart';
import '../home/home screen/page/Home_screen.dart';
import '../sign up/Signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// Skip button (top-left)
                    Align(
                      alignment: Alignment.topRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const HomeScreen()),
                          );
                        },
                        child: const Text(
                          "Skip",
                          style: TextStyle(
                            color: Colors.black,fontWeight: FontWeight.w400,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Center(
                      child: Image.asset(
                        AppAssets.loginImage,
                        height: 180,
                      ),
                    ),

                    const SizedBox(height: 30),

                    Text(
                      "Welcome to Smart Auctions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Sign in or create an account to explore live auctions, place bids, and win securely.",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    const SizedBox(height: 30),

                    CustomTextField(
                      label: "E-mail",
                      hintText: "Enter email address",
                      isRequired: false,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),


                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const OtpScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(fontSize: 16,color: Colors.white,fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    Container(
                      alignment: Alignment.center,
                      margin: EdgeInsets.only(
                          top: 10),
                      child:  RichText(text: TextSpan(
                        text: 'Don’t have any account? ',style: const TextStyle(fontSize: 12,color: Colors.black),
                        children:  <TextSpan>[
                          TextSpan(text: 'SignUp',style:const  TextStyle(fontSize: 14,color: Colors.black,fontWeight: FontWeight.bold),
                              recognizer:TapGestureRecognizer()..onTap= (){
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                                );
                              }  ),
                        ],
                      ),
                      ),
                    ),]
              ),),),)
    );
  }
}
