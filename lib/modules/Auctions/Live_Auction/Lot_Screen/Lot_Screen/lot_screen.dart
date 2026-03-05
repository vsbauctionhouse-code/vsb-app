import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../../core/widgets/custom_back_buttons.dart';
import '../../../../../core/widgets/customtext_fields.dart';
import '../../../deposit/provider/currentBid_provider.dart';
import '../../../provider/auction_provider.dart';
import '../Lot_Detail_screen/lot_detail_screen.dart';

class LotScreen extends StatefulWidget {
  final String auctionId;
  final String appBarTitle;
  final String auctionTime;

  const LotScreen({
    super.key,
    required this.auctionId,
    required this.appBarTitle,required this.auctionTime});

  @override
  State<LotScreen> createState() => _LotScreenState();
}

class _LotScreenState extends State<LotScreen> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<AuctionProvider>().fetchLotsByAuction(widget.auctionId);
    });
  }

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
        title: Text("${widget.appBarTitle} - Lot",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Consumer<AuctionProvider>(
          builder: (context, provider, _) {
            final isLoading = provider.isLotLoading(widget.auctionId);
            final lots = provider.getLots(widget.auctionId);
            final error = provider.getLotError(widget.auctionId);

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
                child: Column(
                  children: [
                    SearchFilterRow(
                      onChanged: (value) { },
                      onFilterTap: () {
                        openFilterBottomSheet(context);
                        },
                    ),
                    SizedBox(height: 10,),

                    if (isLoading)  /// 🔄 LOADING
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 4,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 275,
                        ),
                        itemBuilder: (_, _) =>
                        const LotCardShimmer(),
                      )
                    else if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Text(error,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )

                    /// 📭 EMPTY
                    else if (lots.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Text("No lots found"),
                      )

                      /// ✅ DATA
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: lots.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 255
                          ),
                          itemBuilder: (context, index) {
                            final lot = lots[index];
                            return ChangeNotifierProvider(
                                create: (_) => CurrentBidProvider()
                                  ..fetchCurrentBid(
                                    auctionId: widget.auctionId,
                                    lotId: lot.id,
                                  ),
                                child: Consumer<CurrentBidProvider>(
                                    builder: (context, bidProvider, _) {
                                      String bidText = "₹0";

                                      if (bidProvider.isLoading) {
                                        bidText = "Loading...";
                                      } else if (bidProvider.errorMessage != null) {
                                        bidText = "₹0";
                                      } else {
                                        bidText = "₹${bidProvider.currentBid}";
                                      }
                                      return CommonFilterCard(
                                        image: lot.lotImage,
                                        timerText: widget.auctionTime,
                                        title: lot.lotName,
                                        label: "Estimate Price",
                                        estimate: "Current Bid",
                                        amount: "₹ ${lot.estimatePrice}",
                                        bidAmount: bidText,
                                        onTap: () {
                                          changeScreen(context, LotDetailScreen(
                                              lotId: lot.id,
                                              auctionId: widget.auctionId,
                                              showBottomBar:
                                              widget.appBarTitle.trim().toLowerCase() == "live auctions",
                                              auctionTime:widget.auctionTime));
                                          },
                                      );
                                      },
                                ),
                            );
                            },
                        )
                  ],
                ),
              ),
            );
          }),
    );
  }
}
class LotCardShimmer extends StatelessWidget {
  const LotCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}