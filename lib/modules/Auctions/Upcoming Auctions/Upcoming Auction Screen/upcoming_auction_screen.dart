import 'package:flutter/material.dart';

import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../Live_Auction/Lot_Screen/Lot_Detail_screen/lot_detail_screen.dart';
import '../Upcoming Bid screen/upcoming_bid_screen.dart';
import '../Upcoming Follow screen/upcoming_follow.dart';
import '../Upcoming Lot Screen/upcoming_lot_screen.dart';

class UpcomingAuctionScreen extends StatefulWidget {
  final String appBarTitle;

  const UpcomingAuctionScreen({super.key,
    required this.appBarTitle,});

  @override
  State<UpcomingAuctionScreen> createState() => _UpcomingAuctionScreenState();
}

class _UpcomingAuctionScreenState extends State<UpcomingAuctionScreen> {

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
      appBar: CustomAppBar(
        title: widget.appBarTitle,
      ),
      // appBar: AppBar(
      //   backgroundColor: appWhite,
      //   elevation: 0,
      //   scrolledUnderElevation: 0,
      //   leadingWidth: 44,
      //   leading: const Padding(
      //     padding: EdgeInsets.only(left: 8),
      //     child: CustomBackButtons(),
      //   ),
      //   title: const Text(
      //     "Upcoming Auctions",
      //     style: TextStyle(
      //       fontSize: 18,
      //       fontWeight: FontWeight.w600,
      //       color: Colors.black,
      //     ),
      //   ),
      //   centerTitle: true,
      // ),
      backgroundColor: appWhite,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 8.0),
          child: Column(
            children: [
              SizedBox(
                height: 189,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child:Image.asset(
                        AppAssets.auctionBanner,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),

                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.access_time, size: 12, color: Colors.black),
                            SizedBox(width: 4),
                            Text(
                              "1d 5h",
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: InkWell(
                        onTap: () {
                          // follow auction logic
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Follow Auction",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SearchFilterRow(
                onChanged: (value) {
                  // search logic
                },
                onFilterTap: () {
                  openFilterBottomSheet(context);
                },
              ),
              SizedBox(height: 12,),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: 4, // number of categories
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
                      changeScreen(context, LotDetailScreen());
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child:IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: BottomActionButton(
                    label: "Lot",
                    onTap: () {
                      changeScreen(context, const UpcomingLotScreen());
                    },
                  ),
                ),

                VerticalDivider(
                  width: 16, thickness: 1, color: Colors.grey.shade300,
                ),

                Expanded(
                  child: BottomActionButton(
                    label: "Bid",
                    onTap: () {
                      changeScreen(context, const UpcomingBidScreen());
                    },
                  ),
                ),

                VerticalDivider(
                  width: 16, thickness: 1, color: Colors.grey.shade300,
                ),

                Expanded(
                  child: BottomActionButton(
                    label: "Follow",
                    onTap: () {
                      changeScreen(context, const UpcomingFollow());
                    },
                  ),
                ),
              ],
            ),
          ),

        ),
      ),

    );
  }
}
