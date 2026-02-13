import 'package:flutter/material.dart';
import '../../../../../core/common/dimensions.dart';
import '../../../../../core/constant/app_assets.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../../core/widgets/Place_BidRow.dart';
import '../../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../../core/widgets/custom_back_buttons.dart';
import '../../../../../core/widgets/custom_rows.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {

  int selectedIndex = 0;

  final List<String> images = [
    AppAssets.clock,
    AppAssets.clock1,
    AppAssets.clock2,
    AppAssets.clock3,
    AppAssets.clock,
    AppAssets.clock1,
    AppAssets.clock2,
  ];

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
              child: BidInstructionSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  final TextEditingController bidController = TextEditingController();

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
          "Item Details",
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
          padding: const EdgeInsets.symmetric(vertical: 4.0,horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              images[selectedIndex],
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const HeightGap(gap: 0.010),

                          /// DOT INDICATOR
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              images.length,
                                  (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                height: 6,
                                width: selectedIndex == index ? 18 : 6,
                                decoration: BoxDecoration(
                                  color: selectedIndex == index
                                      ? Colors.black
                                      : Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    SizedBox(
                      width: 50,
                      child: ListView.builder(
                        itemCount: images.length > 4 ? 4 : images.length,
                        itemBuilder: (context, index) {
                          final bool isLast =
                              index == 3 && images.length > 4;

                          return GestureDetector(
                            onTap: () {
                              if (!isLast) {
                                setState(() => selectedIndex = index);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      images[index],
                                      height: 40,
                                      width: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  /// +5 OVERLAY
                                  if (isLast)
                                    Container(
                                      height: 40,
                                      width: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "+${images.length - 4}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Waltham, pocket watch,\n hunter, 56.5 mm.",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Follow",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const HeightGap(gap: 0.020),
              PriceRowContainer(
                label: "Auction Closes",
                amount: "Dec 23, 11:45 PM IST",
              ),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Reserved Price",
                amount: "2,650 INR",
              ),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Estimate",
                amount: "10,000 INR",
              ),
              const HeightGap(gap: 0.010),
              const Text(
                "Wear due to age and use",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const HeightGap(gap: 0.010),
              const Text(
                "14K gold, lever escapement, circa 1907. Weight 155 Case no. 93154, Movement no. 15658278.",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              const HeightGap(gap: 0.010),
              bullet("The movement is running at the time of cataloguing",),
              bullet("No guarantee of future function"),
              bullet("Movement not tested for timekeeping accuracy"),
              bullet("May require servicing at buyer’s expense"),
              bullet("No warranty of water resistance"),
              const HeightGap(gap: 0.010),
              const Text(
                "Potential buyers should inspect each watch to satisfy themselves as to condition.",
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "What will the transport cost?",onTap: (){},),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Purchasing info",onTap: (){},),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Contact Info",onTap: (){},),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Check Bid History (16)",onTap: (){},),
              const HeightGap(gap: 0.020),
              InfoCard(),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Current Bid",
                amount: "2,650 INR",
              ),
              const HeightGap(gap: 0.010),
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
        child:  PlaceBidRow(
          controller: bidController,
          onPlaceBid: () {
            openFilterBottomSheet(context);
          },
        ),
      ),
    );
  }
}

