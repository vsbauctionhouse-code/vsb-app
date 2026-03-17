import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/common/dimensions.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/common/toaster.dart';
import '../../../../../core/constant/app_assets.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../../core/widgets/Place_BidRow.dart';
import '../../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_buttons.dart';
import '../../../../../core/widgets/custom_rows.dart';
import '../../../../Profile/Profile/provider/profile_provider.dart';
import '../../../deposit/provider/bidPayment_Provider.dart';
import '../../../deposit/provider/currentBid_provider.dart';
import '../../../provider/auction_provider.dart';
import '../item_detail_screen/item_detail_screen.dart';

class LotDetailScreen extends StatefulWidget {
  final String lotId;
  final String auctionTime;
  final bool showBottomBar;
  final String auctionId;

  const LotDetailScreen({super.key,required this.lotId,required this.auctionTime,
  this.showBottomBar = true, required this.auctionId});

  @override
  State<LotDetailScreen> createState() => _LotDetailScreenState();
}

class _LotDetailScreenState extends State<LotDetailScreen> {
  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.90,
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
  void transportCostSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.55,
      builder: (controller) => TransportCostSheet(scrollController: controller,),
    );
  }
  void purchaseInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.65,
      builder: (controller) => PurchaseInfoSheet(scrollController: controller,),
    );
  }
  void contactInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.50,
      builder: (controller) => ContactInfoSheet(scrollController: controller,),
    );
  }
  void openHistorySheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.55,
      builder: (controller) => BidHistorySheet(scrollController: controller,),
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<AuctionProvider>();
      await provider.fetchLotDetails(widget.lotId);

      final lot = provider.getLotDetails(widget.lotId);
      if (lot != null) {
        provider.fetchProductsByIds(lot.productIds ?? []);
      }

      context.read<CurrentBidProvider>().fetchCurrentBid(
        auctionId: widget.auctionId,
        lotId: widget.lotId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(
        builder: (context, provider, _) {

          final isLoading = provider.isLotDetailsLoading(widget.lotId);
          final error = provider.getLotDetailsError(widget.lotId);
          final lot = provider.getLotDetails(widget.lotId);
          final products = provider.getProductsByIds(lot?.productIds ?? []);

          final bidProvider = context.watch<CurrentBidProvider>();

          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: appWhite,
            appBar: const CustomAppBar(
              title: "Lot Details",
            ),
            // appBar: AppBar(
            //   backgroundColor: appWhite,
            //   elevation: 0,
            //   scrolledUnderElevation: 0,
            //   leadingWidth: 44,
            //   leading: Padding(
            //     padding: const EdgeInsets.only(left: 8),
            //     child: CustomBackButtons(),
            //   ),
            //   title: const Text("Lot Details",
            //     style: TextStyle(
            //         fontSize: 18, fontWeight: FontWeight.w400, color: Colors.black),
            //   ),
            //   centerTitle: true,
            // ),
            body: error != null
                ? Center(child: Text(error))
                : (isLoading && lot == null)
                ? _buildShimmer()
                : lot == null
                ? const Center(child: Text("No lot details found"))
                :SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Lot name",
                          style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600,),),

                        FollowButton(
                          lotId: widget.lotId,
                        ),
                      ],
                    ),
                    const HeightGap(gap: 0.010),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount:  products.length,
                        // number of categories
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 152
                        ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return LotDetailCard(
                            image: product.productPhotos.isNotEmpty
                                ? product.productPhotos.first
                                : AppAssets.fruitBasket,
                            title: product.productName,
                            // title: "A 27-piece coffee service,The Seagull, Bing & Grøndahl, Denmark.",
                            label: "Estimate Bid",
                            onTap: () {
                              changeScreen(context, ItemDetailScreen(
                                productId: product.id,
                                auctionId: "",
                                showcurrentbid: false,
                                showBottomBar: false,
                                auctionTime: widget.auctionTime,
                              ));
                            },
                          );
                        },
                      ),
                    ),
                    const HeightGap(gap: 0.020),
                    PriceRowContainer(
                      label: "Auction Closes",
                      amount: widget.auctionTime,
                    ),
                    const HeightGap(gap: 0.010),
                    PriceRowContainer(
                      label: "Reserved Price",
                      amount:  "${lot.reservePrice ?? "0"} INR",
                    ),
                    const HeightGap(gap: 0.010),
                    PriceRowContainer(
                      label: "Current Bid",
                      amount: bidProvider.isLoading
                          ? "Loading..."
                          : bidProvider.errorMessage != null
                          ? bidProvider.errorMessage!
                          : "${bidProvider.currentBid} INR",
                    ),
                    const HeightGap(gap: 0.010),
                    PriceRowContainer(
                      label: "Estimate Price",
                      amount: "${lot.estimatePrice ?? "0"} INR",
                    ),
                    const HeightGap(gap: 0.010),
                    // Text("Wear due to age and use.", style: TextStyle(
                    //   fontSize: 16,
                    //   fontWeight: FontWeight.w600,
                    //   fontFamily: AppFonts.timesNewRoman, color: Colors.black,),),
                    // const HeightGap(gap: 0.010),
                    // Text(
                    //   "14K gold, lever escapement, circa 1907. Weight 155g Case no. 93154, Movement no. 15658278.",
                    //   style: TextStyle(
                    //     fontSize: 14,
                    //     fontWeight: FontWeight.w400, color: Colors.black,),),
                    // const HeightGap(gap: 0.010),
                    // bullet("The movement is running at the time of cataloguing",),
                    // bullet("No guarantee of future function"),
                    // bullet("Movement not tested for timekeeping accuracy"),
                    // bullet("May require servicing at buyer’s expense"),
                    // bullet("No warranty of water resistance"),
                    // const HeightGap(gap: 0.0010),
                    Html(
                      data: lot.lotDescription ?? "",
                    ),
                    InfoRowContainer(
                      label: "What will the transport cost?", onTap: () {
                      transportCostSheet(context);},),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(label: "Purchasing info", onTap: () {
                      purchaseInfoSheet(context);},),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(label: "Contact Info", onTap: () {
                      contactInfoSheet(context);},),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(label: "Check Bid History (8)", onTap: () {
                      openHistorySheet(context);},),

                    // const HeightGap(gap: 0.020),
                    // InfoCard(
                    //   sellerEmail: "",
                    //   sellerImage: "",
                    //   sellerMobile: "",
                    //   sellerName: "",
                    // ),
                    const HeightGap(gap: 0.020),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: widget.showBottomBar ? _bottomPriceBar() : null,
            // bottomNavigationBar: _bottomPriceBar(),
          );
        });
  }
  Widget _bottomPriceBar() {
    final profileProvider = context.watch<ProfileProvider>();
    final depositPaid = profileProvider.profile?.depositPaid ?? false;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child:  SafeArea(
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
          child: Consumer<BidPaymentProvider>(
            builder: (context, provider, _) {
              return PlaceBidRow(
                controller: bidController,
                depositPaid: depositPaid,
                isLoading: provider.isLoading,
                onLockedTap: () {
                  openFilterBottomSheet(context);
                  },

                onPlaceBid: () async {
                  if (provider.isLoading) return;
                  final enteredAmount = int.tryParse(bidController.text.trim()) ?? 0;

                  if (enteredAmount <= 0) {
                    showSnackBar("Enter valid bid amount", context);
                    return;
                  }
                  final success = await provider.createBidOrder(
                    context: context,
                    amount: enteredAmount,
                    auctionId: widget.auctionId,
                    sellerId: "", // pass correct sellerId
                    lotId: widget.lotId,
                  );
                  if (success) {
                    FocusScope.of(context).unfocus();
                    bidController.clear();

                    context.read<CurrentBidProvider>().fetchCurrentBid(
                      auctionId: widget.auctionId,
                      lotId: widget.lotId,
                    );
                  }
                  },
              );
              },
          ),
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 20,
              width: 150,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 10,
              mainAxisExtent: 152,
            ),
            itemBuilder: (_, _) {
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
            },
          ),
        ],
      ),
    );
  }

  Future<bool?> showVerifyPaymentDialog(
      BuildContext context, {
        required int amount,
        required String auctionId,
        required String lotId,
        required String sellerId,
      })
  {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1E1E2C),
                  Color(0xFF2D2D44),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white70,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// Title
                const Text(
                  "Verify Your Payment",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),


                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 18, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Bid Amount",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text("₹ $amount",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.greenAccent,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {},
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      backgroundColor: Colors.greenAccent,
                      elevation: 8,
                      shadowColor: Colors.greenAccent.withValues(alpha: 0.6),
                    ),
                    child: const Text(
                      "Pay Now",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                /// Small Note
                const Text(
                  "Secure payment gateway enabled",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}



