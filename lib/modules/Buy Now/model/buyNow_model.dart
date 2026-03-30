class BuyNowResponse {
  final int code;
  final String message;
  final List<BuyNowItem> data;

  BuyNowResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BuyNowResponse.fromJson(Map<String, dynamic> json) {
    return BuyNowResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? "",
      data: json['data'] != null
          ? List<BuyNowItem>.from(
        json['data'].map((x) => BuyNowItem.fromJson(x)),
      )
          : [],
    );
  }
}

class BuyNowItem {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int sellPrice;
  final bool isActive;
  final bool isFavourite;

  BuyNowItem({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.sellPrice,
    required this.isActive,
    required this.isFavourite,
  });

  factory BuyNowItem.fromJson(Map<String, dynamic> json) {
    return BuyNowItem(
      id: json['_id'] ?? "",
      productName: json['productName'] ?? "",
      productPhotos: json['productPhotos'] != null
          ? List<String>.from(json['productPhotos'])
          : [],
      sellPrice: json['sellPrice'] ?? 0,
      isActive: json['isActive'] ?? false,
      isFavourite: json['isFavourite'] ?? false,
    );
  }
}




// class OtpScreen extends StatefulWidget {
//   const OtpScreen({super.key});
//
//
//   @override
//   State<OtpScreen> createState() => _OtpScreenState();
// }
//
// class _OtpScreenState extends State<OtpScreen> {
//   TextEditingController otpController = TextEditingController();
//   Timer? _timer;
//   int _remainingSeconds = 30;
//   bool _canResend = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _startTimer();
//   }
//
//   void _startTimer() {
//     _remainingSeconds = 30;
//     _canResend = false;
//     setState(() {});
//
//     _timer?.cancel();
//     _timer = Timer.periodic(Duration(seconds: 1), (timer) {
//       if (_remainingSeconds > 0) {
//         _remainingSeconds--;
//         setState(() {});
//       } else {
//         _canResend = true;
//         timer.cancel();
//         setState(() {});
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: warmOffWhite,
//       body: SafeArea(
//         bottom: false,
//         child: LayoutBuilder(
//           builder: (context, constraints) {
//             return SingleChildScrollView(
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   minHeight: constraints.maxHeight,
//                 ),
//                 child: IntrinsicHeight(
//                   child: SizedBox(
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 12,
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           HeightGap(gap: 0.02),
//                           Center(child: Image.asset(AppAssets.appLogo,width: 100,height: 60,)),
//                           HeightGap(gap: 0.04),
//                           CustomText(
//                             "Verify your mobile number",
//                             fontSize: 18,
//                             fontWeight: FontWeight.w700,
//                             color: themeFontBlack,
//                           ),
//                           TitleSpacing(),
//                           CustomText(
//                             "Enter the 6-digit verification code sent to your registered mobile number to continue securely.",
//                             fontSize: 14,
//                             fontWeight: FontWeight.w300,
//                             color: themeBlack,
//                           ),
//                           SectionSpacing(),
//                           Row(
//                             children: [
//                               Baseline(
//                                 baseline: 18,
//                                 baselineType: TextBaseline.alphabetic,
//                                 child: SvgAsset(
//                                   svgUrl: AppAssets.editIcon,
//                                   width: 16,
//                                   height: 16,
//                                 ),
//                               ),
//                               WidthGap(gap: 0.01),
//                               Baseline(
//                                 baseline: 18,
//                                 baselineType: TextBaseline.alphabetic,
//                                 child: CustomText(
//                                   "Edit Mobile Number",
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w400,
//                                   decoration: TextDecoration.underline,
//                                   decorationThickness: 0.2,
//
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           SectionSpacing(),
//
//                           PinCodeTextField(
//                             inputFormatters: [
//                               FilteringTextInputFormatter.digitsOnly,
//                             ],
//                             appContext: context,
//                             length: 6,
//                             errorTextSpace: 20,
//                             validator: Validators.otpNumberValidator,
//                             keyboardType: TextInputType.number,
//                             cursorColor: themeBlack,
//
//                             obscureText: false,
//                             animationType: AnimationType.fade,
//
//                             pinTheme: PinTheme(
//                               shape: PinCodeFieldShape.circle,
//                               borderRadius: BorderRadius.circular(8),
//                               fieldHeight: 48,
//                               fieldWidth: 48,
//                               activeFillColor: Colors.white,
//                               selectedColor: themeBlack,
//                               inactiveColor: Colors.grey.shade400,
//                               inactiveFillColor: Colors.white,
//                               selectedFillColor: Colors.white,
//                               activeColor: themeBlack,
//                               inactiveBorderWidth: 1,
//                               selectedBorderWidth: 1,
//                               activeBorderWidth: 1,
//                             ),
//
//                             animationDuration: const Duration(milliseconds: 300),
//                             enableActiveFill: true,
//
//                             onCompleted: (v) {},
//                             onChanged: (value) {
//                               otpController.text = value;
//
//                             },
//                           ),
//
//                           HeightGap(gap: 0.01),
//                           Center(
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//
//                                 const CustomText(
//                                   "Didn’t receive the code? ",
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w300,
//                                   color: themeBlack,
//                                 ),
//
//                                 _canResend
//                                     ? InkWell(
//                                   onTap: () {
//                                     _startTimer();
//                                   },
//                                   child: const CustomText(
//                                     "Resend code",
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w700,
//                                     color: themeFontBlack,
//                                     fontStyle: FontStyle.italic,
//                                   ),
//                                 )
//                                     : CustomText(
//                                   "Resend in $_remainingSeconds seconds.",
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w300,
//                                   color: themeFontBlack,
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Spacer(),
//                           MyButton(
//                             onTap: () {
//                               NavigationService.changeScreen(BasicInfoScreen());
//                             },
//                             buttonText: "Verify OTP",
//                             buttonColor: themeBlack,
//                             buttonTextColor: themeWhite,
//                           ),
//                           HeightGap(gap: 0.01)
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }