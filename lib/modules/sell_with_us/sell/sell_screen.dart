import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../Submission_Form/submission_form.dart';
import '../dialog/sell_type_dialog.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  SellType? _sellType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askSellType());
  }

  Future<void> _askSellType() async {
    final type = await SellTypeDialog.show(context);
    if (!mounted) return;

    if (type == null) {
      NavigationService.pop();
      return;
    }
    setState(() => _sellType = type);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Sell with Galleria VSB",
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "How it works",
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: themeBlack,
                    fontFamily: AppFonts.helvetica,
                ),
              ),
               Text(
                "Just 3 steps and in less than 15 mins....",
                style: TextStyle(
                    fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: themeBlack.withValues(alpha: 0.8),
                  fontFamily: AppFonts.helvetica,
                ),
              ),

              const HeightGap(gap: 0.020),

              SellRow(
                  circleText: "1",
                  label: "Describe the item",
                  circleColor: primaryColor,
                ),
              _dashedLine(),

              SellRow(
                  circleText: "2",
                  label: "Upload 3-5 Photos",
                  circleColor: primaryColor,
                ),
              _dashedLine(),

              SellRow(
                circleText: "3",
                label: "Review and Submit",
                circleColor: primaryColor,
              ),

              const HeightGap(gap: 0.020),

             Center(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: themeBlack,
                    fontFamily: AppFonts.helvetica

                  ),
                  children: [
                    TextSpan(text: "Check the "),
                    TextSpan(
                      text: "checklist",
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        color: themeBlack
                      ),
                    ),
                    TextSpan(text: " before you begin."),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 80),
            ],
          ),
        ),
      ),

      bottomNavigationBar: _bottomPriceBar(),
    );
  }

  Widget _bottomPriceBar() {
    return SafeArea(

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: SwipeToStartButton(
          onComplete: () {
            final type = _sellType;
            if (type == null) return;
            NavigationService.push(SubmissionForm(sellType: type));
          },
        ),
        // child: SwipeToStartButton(
        //   onComplete: () {
        //     NavigationService.push( SubmissionForm(sellType: _sellType));
        //   },
        // ),

      ),

    );
  }

  Widget _dashedLine() {
    return Padding(
      padding: const EdgeInsets.only(left: 18),
      child: Column(
        children: List.generate(
          6,
              (_) => Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            height: 4,
            width: 2,
            color: themeBlack.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }

}


