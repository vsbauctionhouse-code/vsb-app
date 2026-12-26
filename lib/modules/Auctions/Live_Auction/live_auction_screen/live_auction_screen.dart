import 'dart:async';
import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/utils/get_youtube_video_id.dart';
import '../../../../core/utils/is_login.dart';
import '../../../../core/utils/time_date_format.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_cached_image.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../../core/widgets/shimmer_effects.dart';
import '../../../home/bottomsheet/open_filter_bottom_sheet.dart';
import '../../provider/auction_provider.dart';
import '../../provider/follow_provider.dart';
import '../bid_auction/bid_auction_screen/bid_auction_screen.dart';
import '../follow_auction_screen/follow_auction_screen.dart';
import '../lot_screen/item_detail_screen/item_detail_screen.dart';
import '../lot_screen/lot_screen_inner/lot_screen.dart';

class LiveAuctions extends StatefulWidget {
  final String auctionId;
  final String banner;
  final DateTime? endDate;
  final String? youtubeUrl;
  final bool favouriteStatus;

  const LiveAuctions({
    super.key,
    required this.auctionId,
    required this.banner,
    required this.youtubeUrl,
    required this.endDate,
    this.favouriteStatus = false,
  });

  @override
  State<LiveAuctions> createState() => _LiveAuctionsState();
}

class _LiveAuctionsState extends State<LiveAuctions> {
  bool _isFollowing = false;
  bool showVideo = false;
  YoutubePlayerController? _controller;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;



  @override
  void initState() {
    super.initState();
    _isFollowing = widget.favouriteStatus;
    final videoId = getYoutubeVideoId(widget.youtubeUrl ?? "");
    if (videoId != null) {
      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(autoPlay: false, showLiveFullscreenButton: true, isLive: true, mute: false,),
      );
    }
    runAfterBuild(()async{await auctionProvider().fetchProductsByAuction(widget.auctionId);});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: "Live Auctions"),
      backgroundColor: appWhite,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
          sliver: SliverToBoxAdapter(child: Column(
            children: [
              SizedBox(
                height: 189,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: showVideo && _controller != null
                          ? YoutubePlayer(
                              controller: _controller!,
                              showVideoProgressIndicator: true,
                            )
                          : CustomCachedImage(
                              height: 189,
                              imageUrl: widget.banner,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: appWhite,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, size: 12, color: themeBlack),
                            const SizedBox(width: 4),
                            Text(
                              getTimeLeft(widget.endDate),
                              style: const TextStyle(
                                  color: themeBlack, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.youtubeUrl != null &&
                        widget.youtubeUrl!.isNotEmpty)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => setState(() => showVideo = !showVideo),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset("assets/images/video.png",
                                  width: 22),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Consumer<FollowProvider>(
                        builder: (context, followProvider, _) {
                          final providerFollowing = followProvider.isFollowingAuction(widget.auctionId);
                          final isFollowing = _isFollowing;
                         // final isFollowing = widget.favouriteStatus || providerFollowing;

                          developerPrint(
                            "UI => auctionId: ${widget.auctionId}, "
                                "favouriteStatus: ${widget.favouriteStatus}, "
                                "providerFollowing: $providerFollowing, "
                                "isFollowing: $isFollowing",
                          );

                          return InkWell(
                            onTap: () {
                              if (requireLogin()) {
                                return;
                              }
                              followProvider.toggleFollowAuction(context: context, auctionId: widget.auctionId,);
                              if (mounted) {
                                setState(() {
                                  _isFollowing = !_isFollowing;
                                });
                              }
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isFollowing
                                    ? Colors.grey[800]
                                    : Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isFollowing ? "Following" : "Follow Auction",
                                style: const TextStyle(
                                    color: appWhite, fontSize: 12),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const HeightGap(gap: 0.010),
              SearchFilterRow(
                controller: _searchController,
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 500), () {
                    context.read<AuctionProvider>().fetchProductsByAuction(
                        widget.auctionId, search: value);
                  });
                },
                onFilterTap: () => openFilterBottomSheet(auctionId: widget.auctionId,isLiveAuction: true),
              ),
              const HeightGap(gap: 0.010),
            ],
          )),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 2),
            sliver: Consumer<AuctionProvider>(
                builder: (context, provider, _) {
                  final isLoading = provider.isProductLoading(widget.auctionId);
                  final products = provider.getProducts(widget.auctionId);
                  final error = provider.getProductError(widget.auctionId);

                  if (isLoading && products.isEmpty) {
                    return SliverToBoxAdapter(child: buildProductGridShimmer());
                  }

                  if (error != null) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Text(error, style: const TextStyle(color: Colors.red)),
                      ),
                    );
                  }

                  if (products.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Center(child: Text("No products found")),
                      ),
                    );
                  }

                  // Builds only the products near the screen, not all at once
                  return SliverGrid.builder(
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 256,
                    ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return CommonFilterCard(
                        image: product.productPhotos.isNotEmpty ? product.productPhotos.first : AppAssets.fruitBasket,
                        timerText: getTimeLeft(widget.endDate),
                        title: product.productName,
                        label: "Estimate Price",
                        estimate: "Current Bid",
                        amount: "${product.estimatePrice} INR",
                        bidAmount: "${product.currentBid} INR",
                        onTap: (){
                          NavigationService.push(
                            ItemDetailScreen(
                              productId: product.id,
                              auctionId: widget.auctionId,
                              auctionTime: formatDate(widget.endDate),
                              activeStatus: product.isActive,
                              favouriteStatus: product.isFavourite,
                              bidAmount: "${product.currentBid} INR"
                            ),
                          );
                        },
                      );
                     },
                  );
                },
              ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: cardBgColor,
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: BottomActionButton(
                    borderRadius: 5,
                    label: "Lot",
                    onTap: () => NavigationService.push(LotScreen(
                      auctionId: widget.auctionId,
                      appBarTitle: "Live Auctions",
                      endDate: widget.endDate,
                    ),)
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    borderRadius: 5,
                    label: "Bid",
                    onTap: () {
                      if (requireLogin()) {
                        return;
                      }
                      NavigationService.push(BidAuctionScreen(auctionId: widget.auctionId),);
                    }
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    borderRadius: 5,
                    label: "Follow",
                    onTap: () =>  NavigationService.push(
                      FollowAuctionScreen(
                        appBarTitle: "Live Auctions - Followed",
                        auctionId: widget.auctionId,
                        auctionTime: getTimeLeft(widget.endDate),
                      ),
                    ),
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


