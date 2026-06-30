import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_cached_image.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../../core/widgets/shimmer_effects.dart';
import '../../deposit/provider/current_bid_provider.dart';
import '../../live_auction/follow_auction_screen/follow_auction_screen.dart';
import '../../live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';
import '../../live_auction/lot_screen/lot_screen_inner/lot_screen.dart';
import '../../provider/auction_provider.dart';
import '../../provider/follow_provider.dart';
import '../upcoming_bid_screen/upcoming_bid_screen.dart';

class UpcomingAuctionScreen extends StatefulWidget {
  final String appBarTitle;
  final String auctionId;
  final String banner;
  final DateTime? endDate;
  final DateTime? startDate;
  final String? youtubeUrl;
  final bool favouriteStatus;

  const UpcomingAuctionScreen(
      {super.key,
      required this.appBarTitle,
      required this.auctionId,
      required this.youtubeUrl,
      this.startDate,
      this.favouriteStatus = false,
      this.endDate,
      required this.banner});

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

    final now = DateTime.now();
    final istEndDate = endDate.toLocal();

    final difference = istEndDate.difference(now);

    if (difference.isNegative) return "Ended";

    final days = difference.inDays;
    final hours = difference.inHours % 24;

    return "${days}d ${hours}h";
  }

  String formatDate(DateTime? date) {
    if (date == null) return "";

    final istDate = date.toLocal();

    return DateFormat('MMM dd, hh:mm a').format(istDate);
  }

  bool showVideo = false;
  YoutubePlayerController? _controller;

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    final data = getYoutubeVideoId(widget.youtubeUrl ?? "");
    print(data);
    if (data != null) {
      _controller = YoutubePlayerController(
        initialVideoId: data,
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
      if (widget.youtubeUrl == null || widget.youtubeUrl!.isEmpty) return;
      print("videoId ${widget.youtubeUrl}");
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPastAuction =
        widget.appBarTitle.toLowerCase().contains("past auctions");
    final isUpcomingAuction =
        widget.appBarTitle.toLowerCase().contains("upcoming auctions");

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.appBarTitle,
      ),
      backgroundColor: appWhite,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          child: Column(
            children: [
              SizedBox(
                height: 189,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: showVideo
                          ? YoutubePlayer(
                              controller: _controller!,
                              showVideoProgressIndicator: true,
                            )
                          : CustomCachedImage(
                              imageUrl: widget.banner,
                              fit: BoxFit.cover,
                              height: 189,
                              width: double.infinity,
                              // errorBuilder: (context, error, stackTrace) {
                              //   return const Center(
                              //     child: Icon(Icons.image, size: 40, color: Colors.grey),
                              //   );
                              //   },
                              // loadingBuilder: (context, child, loadingProgress) {
                              //   if (loadingProgress == null) return child;
                              //   return const Center(
                              //     child: CircularProgressIndicator(strokeWidth: 2),
                              //   );
                              //   },
                            ),
                    ),
                    !isPastAuction
                        ? Positioned(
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
                                  Icon(Icons.access_time,
                                      size: 12, color: Colors.black),
                                  SizedBox(width: 4),
                                  Text(
                                    getTimeLeft(widget.startDate),
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox(),
                    if (widget.youtubeUrl != null &&
                        widget.youtubeUrl!.isNotEmpty)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                showVideo = !showVideo;
                              });
                            },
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
                    if (!isPastAuction)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Consumer<FollowProvider>(
                          builder: (context, followProvider, _) {
                            final isFollowing = widget.favouriteStatus ||
                                followProvider
                                    .isFollowingAuction(widget.auctionId);

                            return InkWell(
                              onTap: () {
                                context
                                    .read<FollowProvider>()
                                    .toggleFollowAuction(
                                      context: context,
                                      auctionId: widget.auctionId,
                                    );
                              },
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
                                    color: appWhite,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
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
                onFilterTap: () {
                  openFilterBottomSheet(context);
                },
              ),
              SizedBox(
                height: 12,
              ),
              Consumer<AuctionProvider>(builder: (context, provider, _) {
                final isLoading = provider.isProductLoading(widget.auctionId);
                final products = provider.getProducts(widget.auctionId);
                final error = provider.getProductError(widget.auctionId);

                if (isLoading && products.isEmpty) {
                  return buildProductGridShimmer();
                }

                if (error != null) {
                  return Text(error, style: const TextStyle(color: Colors.red));
                }

                if (products.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Text("No products found"),
                  );
                }
                return Column(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      itemCount: products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 256),
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return _UpcomingBidCard(
                          key: ValueKey(product.id),
                          auctionId: widget.auctionId,
                          productId: product.id,
                          image: product.productPhotos.isNotEmpty
                              ? product.productPhotos.first
                              : AppAssets.fruitBasket,
                          showTime: !isPastAuction,
                          timerText: getTimeLeft(widget.startDate),
                          title: product.productName,
                          label: isPastAuction ? "" : "Estimate Price",
                          estimate: isPastAuction
                              ? "Last bid amount"
                              : isUpcomingAuction
                                  ? "Reserve Price"
                                  : "Current Bid",
                          amount: isPastAuction
                              ? ""
                              : "${product.estimatePrice} INR",
                          reservePrice: isUpcomingAuction
                              ? "${product.reservePrice} INR"
                              : null,
                          onTap: () => changeScreen(
                            context,
                            ItemDetailScreen(
                              productId: product.id,
                              auctionId: widget.auctionId,
                              startDate: formatDate(widget.startDate),
                              auctionTime: formatDate(widget.endDate),
                              isPastAuction: isPastAuction,
                              isUpcomingAuction: isUpcomingAuction,
                              showBottomBar: false,
                              favouriteStatus: product.isFavourite,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              })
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
                    onTap: () {
                      changeScreen(
                          context,
                          LotScreen(
                            auctionId: widget.auctionId,
                            appBarTitle: widget.appBarTitle,
                            endDate: widget.endDate,
                            isPastAuction: isPastAuction,
                            isUpcomingAuction: isUpcomingAuction,
                          ));
                    },
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    label: "Bid",
                    onTap: () {
                      changeScreen(
                          context,
                          UpcomingBidScreen(
                            appBarTitle: widget.appBarTitle,
                            auctionId: widget.auctionId,
                            auctionTime: isPastAuction
                                ? formatDate(widget.endDate)
                                : getTimeLeft(widget.endDate),
                          ));
                    },
                  ),
                ),
                VerticalDivider(
                    width: 16, thickness: 1, color: Colors.grey.shade300),
                Expanded(
                  child: BottomActionButton(
                    label: "Follow",
                    onTap: () {
                      changeScreen(
                          context,
                          FollowAuctionScreen(
                            appBarTitle: "${widget.appBarTitle} - Followed",
                            auctionId: widget.auctionId,
                            auctionTime: isPastAuction
                                ? formatDate(widget.endDate)
                                : getTimeLeft(widget.endDate),
                            isPastAuction: isPastAuction,
                            isUpcomingAuction: isUpcomingAuction,
                          ));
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

String? getYoutubeVideoId(String url) {
  try {
    Uri uri = Uri.parse(url);
    if (uri.queryParameters.containsKey('v')) return uri.queryParameters['v'];
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (uri.pathSegments.contains('live')) {
      int index = uri.pathSegments.indexOf('live');
      if (uri.pathSegments.length > index + 1)
        return uri.pathSegments[index + 1];
    }
    if (uri.pathSegments.contains('embed')) {
      int index = uri.pathSegments.indexOf('embed');
      if (uri.pathSegments.length > index + 1)
        return uri.pathSegments[index + 1];
    }
    return null;
  } catch (e) {
    return null;
  }
}



class _UpcomingBidCard extends StatefulWidget {
  final String auctionId;
  final String productId;
  final String image;
  final String timerText;
  final bool showTime;
  final String title;
  final String label;
  final String estimate;
  final String amount;
  final String? reservePrice;
  final VoidCallback onTap;

  const _UpcomingBidCard({
    super.key,
    required this.auctionId,
    required this.productId,
    required this.image,
    required this.timerText,
    required this.showTime,
    required this.title,
    required this.label,
    required this.estimate,
    required this.amount,
    this.reservePrice,
    required this.onTap,
  });

  @override
  State<_UpcomingBidCard> createState() => _UpcomingBidCardState();
}

class _UpcomingBidCardState extends State<_UpcomingBidCard> {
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
          final bidAmount = widget.reservePrice ??
              (bidProvider.isLoading
                  ? ''
                  : bidProvider.errorMessage != null
                      ? bidProvider.errorMessage!
                      : '${bidProvider.currentBid} INR');

          return CommonFilterCard(
            onTap: widget.onTap,
            image: widget.image,
            timerText: widget.timerText,
            showTime: widget.showTime,
            title: widget.title,
            label: widget.label,
            estimate: widget.estimate,
            amount: widget.amount,
            bidAmount: bidAmount,
          );
        },
      ),
    );
  }
}
