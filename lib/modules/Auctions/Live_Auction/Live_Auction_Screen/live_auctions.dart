import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/bottom_action_buttons.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../deposit/provider/currentBid_provider.dart';
import '../../provider/auction_provider.dart';
import '../Bid_Auction/Bid_auction_screen/bid_auction_screen.dart';
import '../Lot_Screen/Lot_Screen/lot_screen.dart';
import '../Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../follow_Auction_screen/follow_auction_screen.dart';

class LiveAuctions extends StatefulWidget {
  final String auctionId;
  final String banner;
  final DateTime? endDate;
  final String?youtubeUrl;

  const LiveAuctions({
    super.key,
    required this.auctionId,
    required this.banner,
    required this.youtubeUrl,
    required this.endDate,});

  @override
  State<LiveAuctions> createState() => _LiveAuctionsState();
}

class _LiveAuctionsState extends State<LiveAuctions> {

  bool showVideo = false;
  YoutubePlayerController? _controller;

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

  String getTimeLeft(DateTime? endDate) {
    if (endDate == null) return "";

    final difference = endDate.difference(DateTime.now());

    if (difference.isNegative) return "Ended";

    final days = difference.inDays;
    final hours = difference.inHours % 24;

    return "${days}d ${hours}h";
  }

  @override
  void initState() {
    super.initState();
    final data = getYoutubeVideoId(widget.youtubeUrl??"");
    print(data);
    if (data!=null){
      _controller = YoutubePlayerController(
        initialVideoId:data ,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          showLiveFullscreenButton: true,
          isLive: true,
          mute: false,
        ),
      );}

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchProductsByAuction(widget.auctionId);
      if (widget.youtubeUrl == null || widget.youtubeUrl!.isEmpty) return;
      print("videoId ${widget.youtubeUrl}");
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Live Auctions",
      ),
      backgroundColor: appWhite,
      body: Consumer<AuctionProvider>(
          builder: (context, provider, _) {
            final isLoading = provider.isProductLoading(widget.auctionId);
            final products = provider.getProducts(widget.auctionId);
            final error = provider.getProductError(widget.auctionId);

            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (error != null) {
              return Center(
                child: Text(
                  error,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            if (products.isEmpty) {
              return const Center(
                child: Text(
                  "No products found",
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            return SingleChildScrollView(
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
                                : Image.network(
                              widget.banner,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(Icons.image, size: 40, color: Colors.grey),
                                );
                              },
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                );
                              },
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children:  [
                                  Icon(Icons.access_time, size: 12, color: Colors.black),
                                  SizedBox(width: 4),
                                  Text(getTimeLeft(widget.endDate),
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (widget.youtubeUrl != null && widget.youtubeUrl!.isNotEmpty)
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
                                  child: Image.asset(
                                    "assets/images/video.png",
                                    width: 22,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 8,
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
                      itemCount: products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 256
                      ),
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return ChangeNotifierProvider(
                          create: (_) => CurrentBidProvider()
                            ..fetchCurrentBid(
                              auctionId: widget.auctionId,
                              productId: product.id,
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
                                image: product.productPhotos.isNotEmpty
                                    ? product.productPhotos.first
                                    : AppAssets.fruitBasket,
                                timerText: getTimeLeft(widget.endDate),
                                title: product.productName,
                                label: "Estimate Price",
                                estimate: "Current Bid",
                                amount: "₹${product.estimatePrice}",
                                bidAmount: bidText,
                                onTap: () {
                                  changeScreen(context, ItemDetailScreen(
                                    productId: product.id,
                                    auctionId:widget.auctionId,
                                    auctionTime:getTimeLeft(widget.endDate),
                                    activeStatus:product.isActive,
                                  ),
                                  );
                                  },
                              );
                              },
                          ),
                        );
                        },
                    ),
                  ],
                ),
              ),
            );
          }),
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
                      changeScreen(context,  LotScreen(
                        auctionId: widget.auctionId,
                        appBarTitle: "Live Auctions",
                        auctionTime:getTimeLeft(widget.endDate),
                      ));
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
                      changeScreen(context, BidAuctionScreen(
                        auctionId: widget.auctionId,
                      ));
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
                      changeScreen(context, const FollowAuctionScreen(
                        appBarTitle:  "Live Auctions - Followed",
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


    if (uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }


    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }


    if (uri.pathSegments.contains('live')) {
      int index = uri.pathSegments.indexOf('live');
      if (uri.pathSegments.length > index + 1) {
        return uri.pathSegments[index + 1];
      }
    }


    if (uri.pathSegments.contains('embed')) {
      int index = uri.pathSegments.indexOf('embed');
      if (uri.pathSegments.length > index + 1) {
        return uri.pathSegments[index + 1];
      }
    }

    return null;
  } catch (e) {
    return null;
  }
}

