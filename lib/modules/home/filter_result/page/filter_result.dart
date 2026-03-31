import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../Auctions/Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../../../Auctions/deposit/provider/currentBid_provider.dart';
import '../../../Buy Now/Detail_Page/buyDetail_page.dart';
import '../provider/filter_provider.dart';

class FilterResult extends StatefulWidget {
  final Map<String, dynamic> filters;
  final bool isLiveAuction;

  const FilterResult({super.key,
  required this.filters,this.isLiveAuction = false,});

  @override
  State<FilterResult> createState() => _FilterResultState();
}

class _FilterResultState extends State<FilterResult> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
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

    final now = DateTime.now();
    final istEndDate = endDate.toLocal();

    final difference = istEndDate.difference(now);

    if (difference.isNegative) return "Ended";

    final days = difference.inDays;
    final hours = difference.inHours % 24;

    return "${days}d ${hours}h";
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
      appBar: const CustomAppBar(
        title: "Filter Result",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 12),
          child: Column(
            children: [
              SizedBox(height: 10,),
              Consumer<FilterProvider>(
                  builder: (context, provider, _) {

                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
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
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                                onTap: () {
                                  changeScreen(
                                    context,
                                    BuyDetailPage(
                                      productId: product.id,
                                      price: "${product.sellPrice}",
                                      isActive: product.isActive,
                                    ),
                                  );
                                },
                              );
                            },
                          ),

                        const SizedBox(height: 10),

                        if (auctionProducts.isNotEmpty)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: auctionProducts.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 255,
                            ),
                            itemBuilder: (context, index) {
                              final product = auctionProducts[index];

                              return ChangeNotifierProvider(
                                create: (_) => CurrentBidProvider()
                                  ..fetchCurrentBid(
                                    auctionId: product.auctionId ?? "",
                                    productId: product.id,
                                  ),
                                child: Consumer<CurrentBidProvider>(
                                  builder: (context, bidProvider, _) {

                                    final bidText = bidProvider.isLoading
                                        ? ""
                                        : bidProvider.errorMessage != null
                                        ? "0 INR"
                                        : "${bidProvider.currentBid} INR";

                                    return CommonFilterCard(
                                      image: product.productPhotos.isNotEmpty
                                          ? product.productPhotos.first
                                          : AppAssets.imageNotFound,
                                      timerText: getTimeLeft(product.endDate),
                                      title: product.productName,
                                      label: "Estimate Price",
                                      estimate: "Current Bid",
                                      amount: "${product.estimatePrice ?? 0} INR",
                                      bidAmount: bidText,
                                      onTap: () {
                                        changeScreen(
                                          context,
                                          ItemDetailScreen(
                                            productId: product.id,
                                            auctionId: product.auctionId ?? "",
                                            auctionTime: formatDate(product.endDate),
                                            activeStatus: product.isActive,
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
                    );
                    // return GridView.builder(
                    //   shrinkWrap: true,
                    //   physics: const NeverScrollableScrollPhysics(),
                    //   padding: const EdgeInsets.symmetric(horizontal: 4),
                    //   itemCount: provider.products.length,
                    //   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    //       crossAxisCount: 2,
                    //       crossAxisSpacing: 8,
                    //       mainAxisSpacing: 10,
                    //       mainAxisExtent: 213
                    //   ),
                    //   itemBuilder: (context, index) {
                    //     final product = provider.products[index];
                    //
                    //     final source = product.source.toUpperCase();
                    //
                    //     if (source == "BUYNOW") {
                    //       // BuyNow screen
                    //     } else if (source == "AUCTION") {
                    //       // Auction screen
                    //     }
                    //
                    //     return BuyNowCard(
                    //       image:  product.productPhotos.isNotEmpty
                    //           ? product.productPhotos.first
                    //           : AppAssets.fruitBasket,
                    //       timerText: "",
                    //       isFavourite: false,
                    //       title: product.productName,
                    //       estimate: "Price",
                    //       estAmount: "${product.sellPrice} INR",
                    //         onTap: () {
                    //           if (product.source == "BUYNOW") {
                    //             changeScreen(
                    //               context,
                    //               BuyDetailPage(
                    //                 productId: product.id,
                    //                 price: "${product.sellPrice}",
                    //                 isActive: product.isActive,
                    //               ),
                    //             );
                    //           } else if (product.source == "AUCTION") {
                    //             changeScreen(
                    //               context,
                    //               ItemDetailScreen(
                    //                 productId: product.id,
                    //                 auctionId: product.auctionId,
                    //                 auctionTime: formatDate(product.endDate),
                    //                 activeStatus: product.isActive,
                    //               ),
                    //             );
                    //           }
                    //         }
                    //     );
                    //     // return CommonFilterCard(
                    //     //   image: product.productPhotos.isNotEmpty
                    //     //       ? product.productPhotos.first
                    //     //       : "",
                    //     //   timerText: "2h 15m",
                    //     //   title: product.productName,
                    //     //   label: "Estimate Bid",
                    //     //   estimate: "Current Bid",
                    //     //   amount: "${product.estimatePrice} INR",
                    //     //   bidAmount: "1000 INR",
                    //     //
                    //     // );
                    //     },
                    // );
                  }),
            ],
          ),
        ),
      ),
    );
  }
}
