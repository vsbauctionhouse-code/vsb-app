import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../Bid_Auction/Bid_auction_screen/bid_auction_screen.dart';
import '../Lot_Screen/Lot_Detail_screen/lot_detail_screen.dart';
import '../Lot_Screen/Lot_Screen/lot_screen.dart';
import '../follow_Auction_screen/follow_auction_screen.dart';

class LiveAuctions extends StatefulWidget {
  const LiveAuctions({super.key});

  @override
  State<LiveAuctions> createState() => _LiveAuctionsState();
}

class _LiveAuctionsState extends State<LiveAuctions> {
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
      appBar: const CustomAppBar(
        title: "Live Auctions",
      ),
      backgroundColor: appWhite,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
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
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              "assets/images/video.png",
                              width: 22,
                            ),
                          ),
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
              const HeightGap(gap: 0.010),
              SearchFilterRow(
                onChanged: (value) {
                  // search logic
                },
                onFilterTap: () {
                  openFilterBottomSheet(context);
                },
              ),
              const HeightGap(gap: 0.010),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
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
                      changeScreen(context, const LotScreen());
                    },
                  ),
                ),

                VerticalDivider(
                  width: 16,
                  thickness: 1,
                  color: Colors.grey.shade300,
                ),

                Expanded(
                  child: BottomActionButton(
                    label: "Bid",
                    onTap: () {
                      changeScreen(context, const BidAuctionScreen());
                    },
                  ),
                ),

                VerticalDivider(
                  width: 16, thickness: 1,
                  color: Colors.grey.shade300,
                ),

                Expanded(
                  child: BottomActionButton(
                    label: "Follow",
                    onTap: () {
                      changeScreen(context, const FollowAuctionScreen());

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

