import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/common/dimensions.dart';
import '../../core/widgets/custom_buttons.dart';
import '../../core/widgets/customtext_fields.dart';
import '../OTP/otp_screen.dart';
import '../home/home_screen/page/Home_screen.dart';
import '../sign_up/Signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final nameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        bottomNavigationBar: _bottomBar(),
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
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const HomeScreen()),
                            );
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
                        controller: nameController,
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
                text:  "Continue",
                height: 40,
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const OtpScreen()),
                  );
                },
              ),
              Container(
                alignment: Alignment.center,
                margin: EdgeInsets.only(
                    top: 10),
                child:  RichText(text: TextSpan(
                  text: 'Don’t have any account? ',style: const TextStyle(fontSize: 12,color: Colors.black),
                  children:  <TextSpan>[
                    TextSpan(text: 'SignUp',style:const  TextStyle(fontSize: 14,color: Colors.black,fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,),
                        recognizer:TapGestureRecognizer()..onTap= (){
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const SignupScreen()),
                          );
                        }  ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
