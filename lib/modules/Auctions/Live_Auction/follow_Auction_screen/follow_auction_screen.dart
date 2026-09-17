import 'dart:async';

import 'package:Galleria/core/common/toaster.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../deposit/provider/current_bid_provider.dart';
import '../../provider/follow_provider.dart';
import '../lot_screen/lot_detail_screen/lot_detail_screen.dart';
import '../lot_screen/item_detail_screen/item_detail_screen.dart';

class FollowAuctionScreen extends StatefulWidget {
  final String appBarTitle;
  final String auctionTime;
  final String? startDate;
  final bool isPastAuction;
  final bool isUpcomingAuction;
  final String auctionId;
  final String? startDateFormat;

  const FollowAuctionScreen({
    super.key,
    required this.appBarTitle,
    required this.auctionTime,
    this.isUpcomingAuction = false,
    this.isPastAuction = false,
    required this.auctionId,
    this.startDate,
    this.startDateFormat,
  });

  @override
  State<FollowAuctionScreen> createState() => _FollowAuctionScreenState();
}

class _FollowAuctionScreenState extends State<FollowAuctionScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
          title: Text(
            widget.appBarTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: const BoxDecoration(color: Colors.white),
              child: const TabBar(
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(width: 2.5, color: Colors.black),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
                labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                tabs: [
                  Tab(text: "Followed Sku's"),
                  Tab(text: "Followed Lot's"),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          physics: const BouncingScrollPhysics(),
          children: [
            FollowSku(
              type: "product",
              appBarTitle: widget.appBarTitle,
              auctionTime: widget.auctionTime,
              auctionId: widget.auctionId,
              startDate: widget.startDate??"",
                startDateFormat: widget.startDateFormat??""
            ),
            FollowSku(
              type: "lot",
              appBarTitle: widget.appBarTitle,
              auctionTime: widget.auctionTime,
              auctionId: widget.auctionId,
                startDate: widget.startDate??"",
                startDateFormat: widget.startDateFormat??""
            ),
          ],
        ),
      ),
    );
  }
}

class FollowSku extends StatefulWidget {
  final String type;
  final String appBarTitle;
  final String auctionTime;
  final String auctionId;
  final String startDate;
  final String? startDateFormat;

  const FollowSku({
    super.key,
    required this.type,
    required this.appBarTitle,
    required this.auctionTime,
    required this.auctionId,
    required this.startDate,
    this.startDateFormat,
  });

  @override
  State<FollowSku> createState() => _FollowSkuState();
}

class _FollowSkuState extends State<FollowSku> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    runAfterBuild(()async{await followProvider().fetchFollowList(widget.auctionId, widget.type);});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPastAuction = widget.appBarTitle.toLowerCase().contains("past auctions");
    final isUpcomingAuction = widget.appBarTitle.toLowerCase().contains("upcoming auctions");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12),
      child: Column(
        children: [
          SearchFilterRow(
            controller: _searchController,
            onChanged: (value) {
              if (_debounce?.isActive ?? false) _debounce!.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), () {

                context.read<FollowProvider>().fetchFollowList(
                  widget.auctionId,
                  widget.type,
                  search: value,
                );
              });
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Consumer<FollowProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.followedProducts.isEmpty) {
                  return const Center(child: CustomProgressIndicator());
                }

                if (widget.type == "product") {
                  final products = provider.followedProducts;
                  if (products.isEmpty) {
                    return const Center(child: Text("No followed products"));
                  }
                  return GridView.builder(
                    itemCount: products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      mainAxisExtent: isPastAuction ? 240 : 256,
                    ),
                    itemBuilder: (context, index) {
                      final item = products[index];
                      return CommonFilterCard(
                          image: item.productPhotos.isNotEmpty ? item.productPhotos.first : AppAssets.imageNotFound,
                          timerText: widget.startDateFormat??"",
                          showTime: !isPastAuction,
                          title: item.productName,
                          label: isPastAuction ? "" : "Estimate Price",
                          estimate: isPastAuction ? "Last bid amount" : isUpcomingAuction ? "Reserve Price" : "Current Bid",
                          amount: isPastAuction ? "" : "${item.estimatePrice} INR",
                          isPastAuction: isPastAuction ? false : true,
                          bidAmount: "${item.currentBid} INR",
                          onTap: (){
                            NavigationService.push(
                                  ItemDetailScreen(
                                    auctionTime: widget.auctionTime,
                                    auctionId: widget.auctionId,
                                    showcurrentbid: true,
                                    showBottomBar: false,
                                    startDate: widget.startDate,
                                    isPastAuction: isPastAuction,
                                    isUpcomingAuction: isUpcomingAuction,
                                    productId: item.id,
                                  ),
                            );
                          }

                      );
                      // return _BidCard(
                      //   key: ValueKey(item.id),
                      //   auctionId: widget.auctionId,
                      //   productId: item.id,
                      //   image: item.productPhotos.isNotEmpty
                      //       ? item.productPhotos.first
                      //       : AppAssets.imageNotFound,
                      //   timerText: widget.startDateFormat??"",
                      //   startDateFormat: widget.startDateFormat,
                      //   showTime: !isPastAuction,
                      //   title: item.productName,
                      //   label: isPastAuction ? "" : "Estimate Price",
                      //   estimate: isPastAuction
                      //       ? "Last bid amount"
                      //       : isUpcomingAuction
                      //           ? "Reserve Price"
                      //           : "Current Bid",
                      //   amount: isPastAuction ? "" : "${item.estimatePrice} INR",
                      //   reservePrice: isUpcomingAuction ? "${item.reservePrice} INR" : null,
                      //   onTap: () => changeScreen(
                      //     context,
                      //     ItemDetailScreen(
                      //       auctionTime: widget.auctionTime,
                      //       auctionId: widget.auctionId,
                      //       showcurrentbid: true,
                      //       showBottomBar: false,
                      //       startDate: widget.startDate,
                      //       isPastAuction: isPastAuction,
                      //       isUpcomingAuction: isUpcomingAuction,
                      //       productId: item.id,
                      //     ),
                      //   ),
                      // );
                    },
                  );
                }
                else {
                  final lots = provider.followedLots;
                  if (lots.isEmpty) {
                    return const Center(child: Text("No followed lots"));
                  }
                  return GridView.builder(
                    itemCount: lots.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 10,
                      mainAxisExtent: isPastAuction ? 240 : 256,
                    ),
                    itemBuilder: (context, index) {
                      final item = lots[index];
                      return CommonFilterCard(
                        image: item.lotImage,
                        timerText: widget.startDateFormat??"",
                        showTime: !isPastAuction,
                        title: item.lotName,
                        label: isPastAuction ? "" : "Estimate Bid",
                        estimate: isPastAuction ? "Last bid amount" : isUpcomingAuction ? "Reserve Price" : "Current Bid",
                        amount: isPastAuction ? "" : "${item.estimatePrice} INR",
                          isPastAuction: isPastAuction ? false : true,
                        bidAmount: "${item.currentBid} INR",
                        onTap: (){
                          NavigationService.push(
                              LotDetailScreen(
                                lotId: item.id,
                                auctionId: widget.auctionId,
                                isPastAuction: isPastAuction,
                                isUpcomingAuction: isUpcomingAuction,
                                showBottomBar: widget.appBarTitle.trim().toLowerCase() == "live auctions",
                                auctionTime: widget.auctionTime,
                              )
                          );
                        }

                      );

                      //   _BidCard(
                      //   key: ValueKey(item.id),
                      //   auctionId: widget.auctionId,
                      //   lotId: item.id,
                      //   image: item.lotImage,
                      //   timerText: widget.startDateFormat??"",
                      //   showTime: !isPastAuction,
                      //   title: item.lotName,
                      //   label: isPastAuction ? "" : "Estimate Bid",
                      //   estimate: isPastAuction
                      //       ? "Last bid amount"
                      //       : isUpcomingAuction
                      //           ? "Reserve Price"
                      //           : "Current Bid",
                      //   amount: isPastAuction ? "" : "${item.estimatePrice} INR",
                      //   reservePrice: isUpcomingAuction ? "${item.reservePrice} INR" : null,
                      //   onTap: () => changeScreen(
                      //     context,
                      //     LotDetailScreen(
                      //       lotId: item.id,
                      //       auctionId: widget.auctionId,
                      //       isPastAuction: isPastAuction,
                      //       isUpcomingAuction: isUpcomingAuction,
                      //       showBottomBar:
                      //           widget.appBarTitle.trim().toLowerCase() == "live auctions",
                      //       auctionTime: widget.auctionTime,
                      //     ),
                      //   ),
                      // );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}


class _BidCard extends StatefulWidget {
  final String auctionId;
  final String? productId;
  final String? lotId;
  final String image;
  final String timerText;
  final bool showTime;
  final String title;
  final String label;
  final String estimate;
  final String amount;
  final String? reservePrice;
  final String? startDateFormat;
  final VoidCallback onTap;

  const _BidCard({
    super.key,
    required this.auctionId,
    this.productId,
    this.lotId,
    required this.image,
    required this.timerText,
    required this.showTime,
    required this.title,
    required this.label,
    required this.estimate,
    required this.amount,
    this.reservePrice,
    this.startDateFormat,
    required this.onTap,
  });

  @override
  State<_BidCard> createState() => _BidCardState();
}

class _BidCardState extends State<_BidCard> {
  late final CurrentBidProvider _bidProvider;

  @override
  void initState() {
    super.initState();
    _bidProvider = CurrentBidProvider()
      ..fetchCurrentBid(
        auctionId: widget.auctionId,
        productId: widget.productId,
        lotId: widget.lotId,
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
