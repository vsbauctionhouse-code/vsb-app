import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/common/dimensions.dart';
import '../../../../../core/common/toaster.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/launcher/app_launcher.dart';
import '../../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_buttons.dart';
import '../../../../../core/widgets/custom_cached_image.dart';
import '../../../../../core/widgets/custom_rows.dart';
import '../../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../../../core/widgets/place_bid_row.dart';
import '../../../../auctions/deposit/provider/bid_payment_provider.dart';
import '../../../../auctions/deposit/provider/current_bid_provider.dart';
import '../../../../auctions/provider/auction_provider.dart';
import '../../../../profile/profile_section/provider/profile_provider.dart';

class ItemDetailScreen extends StatefulWidget {
  final String productId;
  final String auctionTime;
  final String? startDate;
  final bool showBottomBar;
  final String auctionId;
  final bool activeStatus;
  final bool favouriteStatus;
  final bool showcurrentbid;
  final bool isPastAuction;
  final bool isUpcomingAuction;
  final bool others;
  final bool showFollowButton;

  const ItemDetailScreen(
      {super.key,
      required this.productId,
      required this.auctionId,
      required this.auctionTime,
      this.startDate,
      this.showcurrentbid = true,
      this.activeStatus = true,
      this.favouriteStatus = false,
      this.isUpcomingAuction = false,
      this.others = false,
      this.isPastAuction = false,
      this.showFollowButton = true,
      this.showBottomBar = true});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final PageController _pageController = PageController();

  bool isGuestUser = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        isGuestUser = prefs.getBool(PrefKeys.isGuestUser) ?? false;
      });

      context.read<AuctionProvider>().fetchProductDetails(widget.productId);

      await context.read<CurrentBidProvider>().fetchCurrentBid(
            auctionId: widget.auctionId,
            productId: widget.productId,
          );
    });
  }

  @override
  void dispose() {
    //  context.read<CurrentBidProvider>().disposeSocket();
    super.dispose();
  }

  int selectedIndex = 0;

  void openFilterBottomSheet(BuildContext context) {
    openCommonBottomSheetSecond(
      context: context,
      initialSize: 0.75,
      item: BidInstructionSheet(),
    );
  }

  void transportCostSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.55,
      builder: (controller) => TransportCostSheet(
        scrollController: controller,
      ),
    );
  }

  void purchaseInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.65,
      builder: (controller) => PurchaseInfoSheet(
        scrollController: controller,
      ),
    );
  }

  void contactInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.50,
      builder: (controller) => ContactInfoSheet(
        scrollController: controller,
      ),
    );
  }

  void openHistorySheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.55,
      builder: (controller) => BidHistorySheet(
        scrollController: controller,
        auctionId: widget.auctionId,
        productId: widget.productId,
        isUpcomingAuction: widget.isUpcomingAuction,
        auctionTime: widget.startDate ?? "",
      ),
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuctionProvider, CurrentBidProvider>(
        builder: (context, provider, bidProvider, _) {
      final isLoading = provider.isProductDetailsLoading(widget.productId);
      final error = provider.getProductDetailsError(widget.productId);
      final product = provider.getProductDetails(widget.productId);

      final images = product?.productPhotos ?? [];
      return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Item Details",
        ),
        body: error != null
            ? Center(child: Text(error))
            : (isLoading && product == null)
                ? _buildShimmer()
                : product == null
                    ? const Center(
                        child: Text("No product details found"),
                      )
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 4.0, horizontal: 8),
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
                                          SizedBox(
                                            height: 180,
                                            child: PageView.builder(
                                              controller: _pageController,
                                              itemCount: images.length,
                                              onPageChanged: (index) {
                                                setState(() =>
                                                    selectedIndex = index);
                                              },
                                              itemBuilder: (context, index) {
                                                return CustomCachedImage(
                                                  imageUrl: images[index],
                                                  borderRadius: 12,
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  // errorBuilder: (_, __, ___) =>
                                                  // const Icon(Icons.image),
                                                );
                                              },
                                            ),
                                          ),
                                          const HeightGap(gap: 0.010),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: List.generate(
                                              images.length,
                                              (index) => Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 3),
                                                height: 6,
                                                width: selectedIndex == index
                                                    ? 18
                                                    : 6,
                                                decoration: BoxDecoration(
                                                  color: selectedIndex == index
                                                      ? Colors.black
                                                      : Colors.grey.shade400,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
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
                                        itemCount: images.length > 4
                                            ? 4
                                            : images.length,
                                        itemBuilder: (context, index) {
                                          final bool isLast =
                                              index == 3 && images.length > 4;

                                          return GestureDetector(
                                            onTap: () {
                                              if (isLast) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        FullImageGallery(
                                                            images: images),
                                                  ),
                                                );
                                              } else {
                                                setState(() =>
                                                    selectedIndex = index);
                                                _pageController
                                                    .jumpToPage(index);
                                              }
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 6),
                                              child: Stack(
                                                children: [
                                                  CustomCachedImage(
                                                    imageUrl: images[index],
                                                    borderRadius: 8,
                                                    height: 40,
                                                    width: 40,
                                                    fit: BoxFit.cover,
                                                  ),
                                                  if (isLast)
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black
                                                            .withValues(
                                                                alpha: 0.6),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "+${images.length - 4}",
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.productName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppFonts.timesNewRoman,
                                        color: themeBlack
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  if (widget.showFollowButton)
                                    FollowButton(
                                      productId: widget.productId,
                                      auctionId: widget.auctionId,
                                      initialFollowing: widget.favouriteStatus,
                                      buttonColor: primaryColor,
                                      followingButtonColor: primaryColor.withValues(alpha: 0.2),
                                      followingButtonTextColor: themeBlack2.withValues(alpha: 0.8),
                                      buttonTextColor: themeBlack2.withValues(alpha: 0.8),
                                    ),
                                ],
                              ),
                              const HeightGap(gap: 0.010),
                              if (widget.isUpcomingAuction)
                                PriceRowContainer(
                                    label: "Auction Start",
                                    amount: widget.startDate ?? ""),
                              if (widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              if (!widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: widget.isPastAuction
                                    ? "Auction Closed on"
                                    : "Auction Closes",
                                amount: widget.auctionTime,
                              ),
                              const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: "Reserved Price",
                                amount: "${product.reservePrice} INR",
                              ),
                              const HeightGap(gap: 0.010),
                              if (!widget.isUpcomingAuction)
                                if (widget.showcurrentbid)
                                  PriceRowContainer(
                                    label: widget.isPastAuction
                                        ? "Last Bid"
                                        : "Current Bid",
                                    amount: bidProvider.isLoading
                                        ? ""
                                        : bidProvider.errorMessage != null
                                            ? bidProvider.errorMessage!
                                            : "${bidProvider.currentBid} INR",
                                  ),
                              if (!widget.isUpcomingAuction)
                                const HeightGap(gap: 0.010),
                              PriceRowContainer(
                                label: "Estimate",
                                amount: "${product.estimatePrice} INR",
                              ),
                              const HeightGap(gap: 0.010),
                              Html(
                                data: product.productDescription,
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                backgroundColor: primaryColor,
                                label: "What will the transport cost?",
                                labelColor: themeBlack2,
                                onTap: () {
                                  transportCostSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                backgroundColor: primaryColor,
                                label: "Purchasing info",
                                labelColor: themeBlack2,
                                onTap: () {
                                  purchaseInfoSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                backgroundColor: primaryColor,
                                label: "Contact Info",
                                labelColor: themeBlack2,
                                onTap: () {
                                  contactInfoSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.010),
                              if (!widget.isUpcomingAuction && !widget.others)
                                InfoRowContainer(
                                  backgroundColor: primaryColor,
                                  labelColor: themeBlack2,
                                  label: "Check Bid History",
                                  onTap: () {
                                    openHistorySheet(context);
                                  },
                                ),
                              HeightGap(gap: 0.02),
                              if (!widget.isUpcomingAuction && widget.others)
                                const HeightGap(gap: 0.01),
                              InfoCard(
                                sellerName: product.sellerInfo?.sellerName ??
                                    "Unknown Seller",
                                sellerMobile:
                                    product.sellerInfo?.sellerMobile ??
                                        "No mobile",
                                sellerEmail: product.sellerInfo?.sellerEmail ??
                                    "No email",
                                sellerImage: product.sellerInfo?.sellerPhoto ??
                                    "Unknown Seller",
                              ),
                              const HeightGap(gap: 0.010),
                              const HeightGap(gap: 0.010),
                            ],
                          ),
                        ),
                      ),
        bottomNavigationBar: (widget.showBottomBar && (widget.activeStatus))
            ? _bottomBar()
            : null,
      );
    });
  }

  Widget _bottomBar() {
    // final profileProvider = context.watch<ProfileProvider>();
    // final auctionProvider = context.watch<AuctionProvider>();

    return Consumer2<ProfileProvider, AuctionProvider>(
        builder: (context, profileProvider, auctionProvider, _) {
      final depositPaid = profileProvider.profile?.depositPaid ?? false;
      final product = auctionProvider.getProductDetails(widget.productId);

      final bottomInset = MediaQuery.of(context).viewInsets.bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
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
                      if (isGuestUser) {
                        showLoginRequiredDialog(context);
                      } else {
                        openFilterBottomSheet(context);
                      }
                    },
                    onPlaceBid: () async {
                      if (isGuestUser) {
                        showLoginRequiredDialog(context);
                      } else {
                        if (provider.isLoading) return;

                        final enteredAmount =
                            int.tryParse(bidController.text.trim()) ?? 0;

                        if (enteredAmount <= 0) {
                          showSnackBar("Enter valid bid amount", context);
                          return;
                        }

                        if (product == null) return;

                        final currentBid =
                            context.read<CurrentBidProvider>().currentBid;

                        if (enteredAmount <= currentBid) {
                          showSnackBar(
                              "Bid must be higher than current bid", context);
                          return;
                        }

                        final sellerId = product.sellerInfo?.id;

                        if (sellerId == null) {
                          ToastUtil.showErrorToast("Seller info not available");
                          return;
                        }

                        final success = await provider.createBidOrder(
                          context: context,
                          amount: enteredAmount,
                          auctionId: widget.auctionId,
                          productId: widget.productId,
                          sellerId: sellerId,
                        );

                        if (success) {
                          FocusScope.of(context).unfocus();
                          bidController.clear();
                        }
                      }
                    },
                  );
                },
              )),
        ),
      );
    });
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 20, width: 200, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(height: 18, width: 120, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class FullImageGallery extends StatelessWidget {
  final List<String> images;

  const FullImageGallery({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: PageView.builder(
        itemCount: images.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: CustomCachedImage(
              imageUrl: images[index],
              fit: BoxFit.contain,
            ),
          );
        },
      ),
    );
  }
}
