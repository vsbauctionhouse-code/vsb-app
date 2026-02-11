import 'package:flutter/material.dart';

import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../Auctions/Live Auction/Lot Screen/Lot_Detail_screen/lot_detail_screen.dart';
import '../Detail Page/buyDetail_page.dart';

class BuyNow extends StatefulWidget {
  const BuyNow({super.key});

  @override
  State<BuyNow> createState() => _BuyNowState();
}

class _BuyNowState extends State<BuyNow> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),
        title: const Text(
          "Buy Now",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: appWhite,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                onChanged: (value) {
                  // search logic
                },
                onFilterTap: () {
                  // openFilterBottomSheet(context);
                },
              ),

              SizedBox(height: 10,),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: 8, // number of categories
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.68, // tweak for card height
                ),
                itemBuilder: (context, index) {
                  return BuyNowCard(
                    image: AppAssets.fruitBasket,
                    timerText: "2h 15m",
                    title: "A 27-piece coffee service,The Seagull, Bing & Grøndahl, Denmark.",
                    estimate: "Price",
                    estAmount: "500 INR",
                    onTap: () {
                      changeScreen(context, BuyDetailPage());
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
