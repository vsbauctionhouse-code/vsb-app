import 'package:flutter/material.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../Submission_Form/submission_form.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const Text(
                "Just 3 steps and in less than 15 mins....",
                style: TextStyle(fontSize: 14),
              ),

              const HeightGap(gap: 0.020),

              _stepWithLine(
                child: desRowContainer(
                  circleText: "1",
                  label: "Describe the item",
                  circleColor: themeBlack,
                ),
              ),
              _stepWithLine(
                child: desRowContainer(
                  circleText: "2",
                  label: "Upload 3-5 Photos",
                  circleColor: themeBlack,
                ),
              ),
              desRowContainer(
                circleText: "3",
                label: "Review and Submit",
                circleColor: themeBlack,
              ),

              const HeightGap(gap: 0.020),

              const Center(
                child: Text(
                  "Check the checklist before you begin.",
                  style: TextStyle(fontSize: 14,fontStyle: FontStyle.italic),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: appWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SwipeToStartButton(
          onComplete: () {
            changeScreen(context, SubmissionForm());
          },
        ),
      ),
    );
  }
}


class VerticalDashedLine extends StatelessWidget {
  final double height;

  const VerticalDashedLine({super.key, this.height = 30});

  @override
  Widget build(BuildContext context) {
    return Column(

      children: List.generate(
        6,
            (index) => Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          width: 2,
          height: 4,
          color: Colors.grey,
        ),
      ),
    );
  }
}

Widget _stepWithLine({required Widget child}) {
  return Column(
    children: [
      child,
      const SizedBox(height: 1),
      const VerticalDashedLine(),
      const SizedBox(height: 1),
    ],
  );
}
