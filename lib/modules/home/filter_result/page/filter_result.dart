import 'package:Galleria/core/network/api_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../bottomsheet/filter_bottom_sheet.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../auctions/live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';
import '../../../auctions/deposit/provider/current_bid_provider.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      developerPrint(widget.filters);
      context.read<FilterProvider>().fetchFilteredProducts(
            context: context,
            filters: widget.filters,
            isLiveAuction: widget.isLiveAuction,
          );
    });
  }

  String formatDate(DateTime? date) {
    if (date == null) return "";
    return DateFormat('MMM dd, hh:mm a').format(date);
  }

  String getTimeLeft(DateTime? endDate) {
    if (endDate == null) return "";
    final difference = endDate.toLocal().difference(DateTime.now());
    if (difference.isNegative) return "Ended";
    return "${difference.inDays}d ${difference.inHours % 24}h";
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
      appBar: const CustomAppBar(title: "Filter Result"),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Consumer<FilterProvider>(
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

                  final buyNowProducts = provider.products
                      .where((p) => p.source.toUpperCase() == "BUYNOW")
                      .toList();
                  final auctionProducts = provider.products
                      .where((p) => p.source.toUpperCase() == "AUCTION")
                      .toList();

                  return Column(
                    children: [
                      if (buyNowProducts.isNotEmpty)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: buyNowProducts.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 213,
                          ),
                          itemBuilder: (context, index) {
                            final product = buyNowProducts[index];
                            return BuyNowCard(
                              image: product.productPhotos.isNotEmpty
                                  ? product.productPhotos.first
                                  : AppAssets.fruitBasket,
                              timerText: "",
                              isFavourite: false,
                              title: product.productName,
                              estimate: "Price",
                              estAmount: "${product.sellPrice} INR",
                              onTap: () => changeScreen(
                                context,
                                BuyDetailPage(
                                  productId: product.id,
                                  price: "${product.sellPrice}",
                                  isActive: product.isActive,
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 10),
                      if (auctionProducts.isNotEmpty)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: auctionProducts.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 255,
                          ),
                          itemBuilder: (context, index) {
                            final product = auctionProducts[index];
                            return _FilterBidCard(
                              key: ValueKey(product.id),
                              auctionId: product.auctionId,
                              productId: product.id,
                              image: product.productPhotos.isNotEmpty
                                  ? product.productPhotos.first
                                  : AppAssets.imageNotFound,
                              timerText: getTimeLeft(product.endDate),
                              title: product.productName,
                              amount: "${product.estimatePrice} INR",
                              onTap: () => changeScreen(
                                context,
                                ItemDetailScreen(
                                  productId: product.id,
                                  auctionId: product.auctionId,
                                  auctionTime: formatDate(product.endDate),
                                  activeStatus: product.isActive,
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterBidCard extends StatefulWidget {
  final String auctionId;
  final String productId;
  final String image;
  final String timerText;
  final String title;
  final String amount;
  final VoidCallback onTap;

  const _FilterBidCard({
    super.key,
    required this.auctionId,
    required this.productId,
    required this.image,
    required this.timerText,
    required this.title,
    required this.amount,
    required this.onTap,
  });

  @override
  State<_FilterBidCard> createState() => _FilterBidCardState();
}

class _FilterBidCardState extends State<_FilterBidCard> {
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
          final bidText = bidProvider.isLoading
              ? ''
              : bidProvider.errorMessage != null
                  ? '0 INR'
                  : '${bidProvider.currentBid} INR';
          return CommonFilterCard(
            onTap: widget.onTap,
            image: widget.image,
            timerText: widget.timerText,
            title: widget.title,
            label: 'Estimate Price',
            estimate: 'Current Bid',
            amount: widget.amount,
            bidAmount: bidText,
          );
        },
      ),
    );
  }
}
