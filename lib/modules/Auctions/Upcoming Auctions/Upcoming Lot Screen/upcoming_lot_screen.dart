import 'package:Galleria/core/common/navigation.dart';
import 'package:flutter/material.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../Live_Auction/Lot_Screen/Lot_Detail_screen/lot_detail_screen.dart';

class UpcomingLotScreen extends StatefulWidget {
  const UpcomingLotScreen({super.key});

  @override
  State<UpcomingLotScreen> createState() => _UpcomingLotScreenState();
}

class _UpcomingLotScreenState extends State<UpcomingLotScreen> {
  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: FilterBottomSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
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
          "Upcoming Auctions - Lot",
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
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                onChanged: (value) {
                  // search logic
                },
                onFilterTap: () {
                  openFilterBottomSheet(context);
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
                    mainAxisExtent: 275
                ),
                itemBuilder: (context, index) {
                  return CommonFilterCard(
                    image: AppAssets.fruitBasket,
                    timerText: "2h 15m",
                    title: "A 27-piece coffee service,The Seagull, Bing & Grøndahl, Denmark.",
                    label: "Estimate Bid",
                    estimate: "Current Bid",
                    amount: "500 INR",
                    estAmount: "1000 INR",
                    onTap: () {
                      changeScreen(context, LotDetailScreen(
                        auctionId: "",
                        lotId: "",
                        auctionTime: "",
                      ));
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
