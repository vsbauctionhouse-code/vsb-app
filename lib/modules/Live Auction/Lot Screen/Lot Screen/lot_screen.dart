import 'package:Galleria/modules/Live%20Auction/Lot%20Screen/Lot_Detail_screen/lot_detail_screen.dart';
import 'package:flutter/material.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/carousal_custom_containers widget.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';

class LotScreen extends StatefulWidget {
  const LotScreen({super.key});

  @override
  State<LotScreen> createState() => _LotScreenState();
}

class _LotScreenState extends State<LotScreen> {

  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75, // 👈 opens at 75%
          minChildSize: 0.5,      // 👈 minimum height
          maxChildSize: 0.9,      // 👈 max height (not full screen)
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
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,

        leadingWidth: 44,

        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),

        title: const Text(
          "Live Auctions - Lot",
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
                  childAspectRatio: 0.58, // tweak for card height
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LotDetailScreen(),
                        ),
                      );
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
