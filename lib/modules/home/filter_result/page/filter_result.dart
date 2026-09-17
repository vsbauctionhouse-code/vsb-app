import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/utils/time_date_format.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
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
  @override
  void initState() {
    super.initState();

    runAfterBuild(()async{await
     filterProvider().fetchFilteredProducts(filters: widget.filters, isLiveAuction: widget.isLiveAuction,);
    });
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
                                  ? product.productPhotos.first : AppAssets.fruitBasket,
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
                              }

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
                            return CommonFilterCard(
                              image: product.productPhotos.isNotEmpty ? product.productPhotos.first : AppAssets.imageNotFound,
                              timerText: getTimeLeft(product.endDate),
                              title: product.productName,
                              label: 'Estimate Price',
                              estimate: 'Current Bid',
                              amount: '${product.estimatePrice} INR',
                              bidAmount: '${product.currentBid} INR',
                              onTap: (){
                                    NavigationService.push(
                                      ItemDetailScreen(
                                        productId: product.id,
                                        auctionId: product.auctionId,
                                        auctionTime: formatDate(product.endDate),
                                        activeStatus: product.isActive,
                                      ),
                                    );
                              },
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

