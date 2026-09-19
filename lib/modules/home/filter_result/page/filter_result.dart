import 'package:Galleria/core/network/api_helper.dart';
import 'package:Galleria/core/widgets/custom_statusbar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';

import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/utils/time_date_format.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';

import '../../../auctions/live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';
import '../../../buy_now/detail_page/buyDetail_page.dart';

import '../provider/filter_provider.dart';

class FilterResult extends StatefulWidget {
  final Map<String, dynamic> filters;
  final bool isLiveAuction;

  const FilterResult({
    super.key,
    required this.filters,
    this.isLiveAuction = false,
  });

  @override
  State<FilterResult> createState() => _FilterResultState();
}

class _FilterResultState extends State<FilterResult> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    runAfterBuild(() async {
      await filterProvider().refreshFilteredProducts(
        filters: widget.filters,
        isLiveAuction: widget.isLiveAuction,
        pageSize: 10,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      final provider = context.read<FilterProvider>();

      if (provider.canLoadMore &&
          !provider.filterListLoading &&
          !provider.isLoading) {
        provider.loadMoreFilteredProducts(
          filters: widget.filters,
          isLiveAuction: widget.isLiveAuction,
          pageSize: 10,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    developerPrint("checkkk    ${widget.filters}");
    return CustomStatusbarScreen(
      navigationColor: appWhite,
      child: Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Filter Result",
        ),
        body: Consumer<FilterProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CustomProgressIndicator());
            }
            if (provider.error != null) {
              return Center(child: Text(provider.error!));
            }
            if (provider.products.isEmpty) {
              return const Center(child: Text("No products found"));
            }


            return SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 12,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        MasonryGridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          itemCount: provider.products.length,
                          itemBuilder: (context, index) {
                            final product = provider.products[index];
                            final isBuyNow = product.source.toUpperCase() == "BUYNOW";
                            final double cardHeight = isBuyNow ? 213 : 255;

                            developerPrint("sourcesdfg  ${product.source}");

                            return SizedBox(
                              height: cardHeight,
                              child: isBuyNow
                                  ? BuyNowCard(
                                key: ValueKey(product.id),
                                image: product.productPhotos.isNotEmpty
                                    ? product.productPhotos.first
                                    : AppAssets.fruitBasket,
                                timerText: "",
                                isFavourite: false,
                                title: product.productName,
                                estimate: "Price",
                                estAmount: "${product.sellPrice} INR",
                                onTap: () {
                                  NavigationService.push(
                                    BuyDetailPage(
                                      productId: product.id,
                                      price: "${product.sellPrice}",
                                      isActive: product.isActive,
                                    ),
                                  );
                                },
                              )
                                  : CommonFilterCard(
                                key: ValueKey(product.id),
                                image: product.productPhotos.isNotEmpty
                                    ? product.productPhotos.first
                                    : AppAssets.imageNotFound,
                                timerText: getTimeLeft(product.endDate),
                                title: product.productName,
                                label: 'Estimate Price',
                                estimate: product.source.toUpperCase()=="PAST"?'Last Bid':product.source.toUpperCase()=="UPCOMING"?'Reserve Price':'Current Bid',
                                amount: '${product.estimatePrice} INR',
                                bidAmount: product.source.toUpperCase()=="UPCOMING"?'${product.reservePrice} INR':'${product.currentBid} INR',
                                onTap: () {
                                  NavigationService.push(
                                    ItemDetailScreen(
                                      productId: product.id,
                                      auctionId: product.auctionId,
                                      auctionTime: formatDate(product.endDate),
                                      activeStatus: product.isActive,
                                        bidAmount: '${product.currentBid} INR',
                                        isPastAuction: product.source.toUpperCase()=="PAST"?true:false,
                                        isUpcomingAuction: product.source.toUpperCase()=="UPCOMING"?true:false
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                        if (provider.filterListLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            child: Center(
                              child: CustomProgressIndicator(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
