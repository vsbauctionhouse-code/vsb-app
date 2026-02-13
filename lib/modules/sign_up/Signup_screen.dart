import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/common/dimensions.dart';
import '../../core/constant/app_assets.dart';
import '../../core/widgets/custom_buttons.dart';
import '../../core/widgets/customtext_fields.dart';
import '../OTP/otp_screen.dart';
import '../home/home_screen/page/Home_screen.dart';
import '../login/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                        // prefixIcon:  Image.asset(
                        //   AppAssets.smsColored,height: 2,
                        // ),
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const HeightGap(gap: 0.020),

                      CustomTextField(
                        label: "Full Name",
                        hintText: "Enter full name",
                        controller: nameController,
                        isRequired: true,
                        obscureText: true,
                      ),

                      const HeightGap(gap: 0.1),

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
                        margin: EdgeInsets.only(top: 10),
                        child:  RichText(text: TextSpan(
                          text: 'Already have an account? ',style: const TextStyle(fontSize: 12,color: Colors.black),
                          children:  <TextSpan>[
                            TextSpan(text: 'Login',style:const  TextStyle(fontSize: 14,color: Colors.black,fontWeight: FontWeight.bold),
                                recognizer:TapGestureRecognizer()..onTap= (){
                                  Navigator.pushReplacement(context,
                                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                                  );
                                }  ),
                          ],
                        ),
                        ),
                      ),]
                ),),),),
        ],
      )
    );
  }

}
