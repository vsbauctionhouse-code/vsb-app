import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../Auctions/Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../../../Buy Now/Detail_Page/buyDetail_page.dart';
import '../provider/filter_provider.dart';

class FilterResult extends StatefulWidget {
  final Map<String, dynamic> filters;

  const FilterResult({super.key,
  required this.filters});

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
      );
    });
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
              // SearchFilterRow(
              //   onChanged: (value) { },
              //   onFilterTap: () {
              //      openFilterBottomSheet(context);
              //   },
              // ),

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

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      itemCount: provider.products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 213
                      ),
                      itemBuilder: (context, index) {
                        final product = provider.products[index];

                        return BuyNowCard(
                          image:  product.productPhotos.isNotEmpty
                              ? product.productPhotos.first
                              : AppAssets.fruitBasket,
                          timerText: "",
                          isFavourite: false,
                          title: product.productName,
                          estimate: "Price",
                          estAmount: "₹${product.sellPrice}",
                          onTap: () {
                            changeScreen(context, BuyDetailPage(
                              productId: product.id,
                              price: "${product.sellPrice}",
                              isActive: true,
                            ));

                            // changeScreen(context, ItemDetailScreen(
                            //   productId: product.id,
                            //   auctionId:widget.auctionId,
                            //   auctionTime:getTimeLeft(widget.endDate),
                            //   activeStatus:product.isActive,
                            // ),
                          },
                        );
                        // return CommonFilterCard(
                        //   image: product.productPhotos.isNotEmpty
                        //       ? product.productPhotos.first
                        //       : "",
                        //   timerText: "2h 15m",
                        //   title: product.productName,
                        //   label: "Estimate Bid",
                        //   estimate: "Current Bid",
                        //   amount: "${product.estimatePrice} INR",
                        //   bidAmount: "1000 INR",
                        //
                        // );
                        },
                    );
                  }),
            ],
          ),
        ),
      ),
    );
  }
}
