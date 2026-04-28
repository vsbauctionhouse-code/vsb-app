import 'dart:async';

import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_cached_image.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../../core/widgets/shimmer_effects.dart';
import '../../deposit/provider/current_bid_provider.dart';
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
  bool showVideo = false;
  YoutubePlayerController? _controller;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: FilterBottomSheet(
                scrollController: scrollController,
                isLiveAuction: true,
                auctionId: widget.auctionId,
              ),
            );
          },
        );
      },
    );
  }

  String getTimeLeft(DateTime? endDate) {
    if (endDate == null) return "";
    final difference = endDate.toLocal().difference(DateTime.now());
    if (difference.isNegative) return "Ended";
    return "${difference.inDays}d ${difference.inHours % 24}h";
  }

  String formatDate(DateTime? date) {
    if (date == null) return "";
    return DateFormat('MMM dd, hh:mm a').format(date.toLocal());
  }

  @override
  void initState() {
    super.initState();
    final videoId = getYoutubeVideoId(widget.youtubeUrl ?? "");
    if (videoId != null) {
      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          showLiveFullscreenButton: true,
          isLive: true,
          mute: false,
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchProductsByAuction(widget.auctionId);
    });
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
                              // errorBuilder: (_, __, ___) => const Center(
                              //   child: Icon(Icons.image, size: 40, color: Colors.grey),
                              // ),
                              // loadingBuilder: (_, child, progress) {
                              //   if (progress == null) return child;
                              //   return const Center(
                              //     child: CircularProgressIndicator(strokeWidth: 2),
                              //   );
                              // },
                            ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time,
                                size: 12, color: Colors.black),
                            const SizedBox(width: 4),
                            Text(
                              getTimeLeft(widget.endDate),
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 10),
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
                          final isFollowing = widget.favouriteStatus ||
                              followProvider
                                  .isFollowingAuction(widget.auctionId);
                          return InkWell(
                            onTap: () => context
                                .read<FollowProvider>()
                                .toggleFollowAuction(
                                  context: context,
                                  auctionId: widget.auctionId,
                                ),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isFollowing
                                    ? Colors.grey[800]
                                    : Colors.black,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isFollowing ? "Following" : "Follow Auction",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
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
                        widget.auctionId,
                        search: value);
                  });
                },
                onFilterTap: () => openFilterBottomSheet(context),
              ),
              const HeightGap(gap: 0.010),
              Consumer<AuctionProvider>(
                builder: (context, provider, _) {
                  final isLoading = provider.isProductLoading(widget.auctionId);
                  final products = provider.getProducts(widget.auctionId);
                  final error = provider.getProductError(widget.auctionId);

                  if (isLoading && products.isEmpty)
                    return buildProductGridShimmer();

                  if (error != null) {
                    return Text(error,
                        style: const TextStyle(color: Colors.red));
                  }

                  if (products.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text("No products found"),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 256,
                    ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _ProductBidCard(
                        key: ValueKey(product.id),
                        auctionId: widget.auctionId,
                        productId: product.id,
                        image: product.productPhotos.isNotEmpty
                            ? product.productPhotos.first
                            : AppAssets.fruitBasket,
                        timerText: getTimeLeft(widget.endDate),
                        title: product.productName,
                        label: "Estimate Price",
                        amount: "${product.estimatePrice} INR",
                        onTap: () => changeScreen(
                          context,
                          ItemDetailScreen(
                            productId: product.id,
                            auctionId: widget.auctionId,
                            auctionTime: formatDate(widget.endDate),
                            activeStatus: product.isActive,
                            favouriteStatus: product.isFavourite,
                          ),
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
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: BottomActionButton(
                    label: "Lot",
                    onTap: () => changeScreen(
                      context,
                      LotScreen(
                        auctionId: widget.auctionId,
                        appBarTitle: "Live Auctions",
                        endDate: widget.endDate,
                      ),
                    ),
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    label: "Bid",
                    onTap: () => changeScreen(
                      context,
                      BidAuctionScreen(auctionId: widget.auctionId),
                    ),
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    label: "Follow",
                    onTap: () => changeScreen(
                      context,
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

// Stable per-item widget owning its own CurrentBidProvider instance.
class _ProductBidCard extends StatefulWidget {
  final String auctionId;
  final String productId;
  final String image;
  final String timerText;
  final String title;
  final String label;
  final String amount;
  final VoidCallback onTap;

  const _ProductBidCard({
    super.key,
    required this.auctionId,
    required this.productId,
    required this.image,
    required this.timerText,
    required this.title,
    required this.label,
    required this.amount,
    required this.onTap,
  });

  @override
  State<_ProductBidCard> createState() => _ProductBidCardState();
}

class _ProductBidCardState extends State<_ProductBidCard> {
  late final CurrentBidProvider _bidProvider;

  @override
  void initState() {
    super.initState();
    _bidProvider = CurrentBidProvider()
      ..fetchCurrentBid(
        auctionId: widget.auctionId,
        productId: widget.productId,
      );
  }

  @override
  void dispose() {
    _bidProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _bidProvider,
      child: Consumer<CurrentBidProvider>(
        builder: (context, bidProvider, _) {
          final bidText = bidProvider.errorMessage != null
              ? "0 INR"
              : "${bidProvider.currentBid} INR";
          return CommonFilterCard(
            image: widget.image,
            timerText: widget.timerText,
            title: widget.title,
            label: widget.label,
            estimate: "Current Bid",
            amount: widget.amount,
            bidAmount: bidText,
            onTap: widget.onTap,
          );
        },
      ),
    );
  }
}

String? getYoutubeVideoId(String url) {
  try {
    final uri = Uri.parse(url);
    if (uri.queryParameters.containsKey('v')) return uri.queryParameters['v'];
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (uri.pathSegments.contains('live')) {
      final index = uri.pathSegments.indexOf('live');
      if (uri.pathSegments.length > index + 1)
        return uri.pathSegments[index + 1];
    }
    if (uri.pathSegments.contains('embed')) {
      final index = uri.pathSegments.indexOf('embed');
      if (uri.pathSegments.length > index + 1)
        return uri.pathSegments[index + 1];
    }
    return null;
  } catch (e) {
    return null;
  }
}
