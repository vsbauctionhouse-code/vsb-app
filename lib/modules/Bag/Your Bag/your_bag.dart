import 'package:flutter/material.dart';

import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';

class YourBag extends StatefulWidget {
  const YourBag({super.key});

  @override
  State<YourBag> createState() => _YourBagState();
}

class _YourBagState extends State<YourBag> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),

        title: const Text(
          "Your Bag",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0,horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              ShippingAddSection(),
              SizedBox(height: 10),
              imageRowSection(),
              SizedBox(height: 10),
              BillingContainer(),
              SizedBox(height: 10),
              Text(
                "Have any questions?",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "It has survived not  only five centuries, but also the leap into electronic typesetting,  remaining essentially unchanged. ",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 8,),
              Row(
                children: [
                  Image.asset(
                    AppAssets.call,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "+44 09876543210",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8,),
              Row(
                children: [
                  Image.asset(
                    AppAssets.call,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "+44 09876543210",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8,),
              Row(
                children: [
                  Image.asset(
                    AppAssets.sms,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "example123@gmail.com",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(),
    );
  }
}
Widget _contactRow(String icon, String text) {
  return Row(
    children: [
      Image.asset(icon, height: 20, width: 20),
      const SizedBox(width: 10),
      Text(
        text,
        style: const TextStyle(fontSize: 13),
      ),
    ],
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
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            "\$ 2,230.00",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              text: "Proceed to Payment",
              onTap: () {
                debugPrint("Proceed to payment");
              },
            ),
          ),
        ],
      ),
    ),
  );
}
