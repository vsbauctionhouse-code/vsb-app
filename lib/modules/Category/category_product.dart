import 'dart:async';

import 'package:Galleria/modules/Category/provider/category_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/common/navigation.dart';
import '../../core/constant/app_assets.dart';
import '../../core/constant/colors.dart';
import '../../core/widgets/Filter_BottomSheet.dart';
import '../../core/widgets/carousal_custom_cards widget.dart';
import '../../core/widgets/custom_appbar.dart';
import '../../core/widgets/customtext_fields.dart';
import '../../core/widgets/shimmer_effects.dart';
import '../Buy Now/Detail_Page/buyDetail_page.dart';
import '../Profile/Favourites/provider/favourite_provider.dart';

class CategoryProduct extends StatefulWidget {
  final String subCategoryName;
  final String? subCategoryId;
  final String? categoryId;

  const CategoryProduct({  super.key,
    required this.subCategoryName,
    this.subCategoryId,
    this.categoryId,});

  @override
  State<CategoryProduct> createState() => _CategoryProductState();
}

class _CategoryProductState extends State<CategoryProduct> {

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  bool isGuestUser = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BuyNowCategoryProvider>().fetchProducts(
        subCategoryId: widget.subCategoryId?.isNotEmpty == true
            ? widget.subCategoryId
            : null,
        categoryId: widget.categoryId,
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
      appBar:  CustomAppBar(
        title: widget.subCategoryName,
      ),
      // appBar: AppBar(
      //   backgroundColor: appWhite,
      //   elevation: 0,
      //   scrolledUnderElevation: 0,
      //   leadingWidth: 44,
      //
      //   leading: Padding(
      //     padding: const EdgeInsets.only(left: 8),
      //     child: CustomBackButtons(),
      //   ),
      //
      //   title:  Text(widget.subCategoryName,
      //     style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),),
      //   centerTitle: true,
      // ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                controller: _searchController,
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 500), () {
                    context.read<BuyNowCategoryProvider>().fetchProducts(
                      subCategoryId: widget.subCategoryId?.isNotEmpty == true
                          ? widget.subCategoryId
                          : null,
                      categoryId: widget.categoryId,search:value
                    );
                  });
                },
                onFilterTap: () {
                  openFilterBottomSheet(context);
                },
              ),

              SizedBox(height: 10,),
              Consumer<BuyNowCategoryProvider>(
                  builder: (context, provider, _) {

                    if (provider.productLoading) {
                      return buildCategoryGridShimmer();
                    }

                    if (provider.products.isEmpty) {
                      return const Center(child: Text("No products found"));
                    }
                    final favProvider = context.watch<FavouriteProvider>();

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: provider.products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 214
                      ),

                      itemBuilder: (context, index) {
                        final item = provider.products[index];
                        bool isFav = favProvider.favouriteModel?.data
                            .any((e) => e.product.id == item.productId) ??false;
                        return BuyNowCard(
                          image:item.photos.isNotEmpty
                              ? item.photos.first
                              : AppAssets.fruitBasket,
                          timerText: "",
                          isFavourite: isFav,
                          onFavouriteTap: () {
                            if (isGuestUser) {
                              showLoginRequiredDialog(context);
                            } else {
                              favProvider.toggleFavourite(
                                context: context,
                                productId: item.productId,
                                isFav: isFav,
                              );
                            }
                          },
                          title: item.productName,
                          estimate: "Price",
                          estAmount: "${item.sellPrice} INR",
                          onTap: () {
                            changeScreen(context, BuyDetailPage(
                              productId: item.productId,
                              price: "${item.sellPrice}",
                              isActive:item.isActive,
                            ));
                          },
                        );
                        //   CommonFilterCard(
                        //   image: item.photos.isNotEmpty
                        //       ? item.photos.first
                        //       : AppAssets.fruitBasket,
                        //   timerText: "2h 15m",
                        //   title: item.productName,
                        //   label: "Estimate Bid",
                        //   estimate: "Current Bid",
                        //   amount: "${item.sellPrice} INR",
                        //   bidAmount: "${item.sellPrice} INR",
                        //
                        //   onTap: () {
                        //     changeScreen(context, BuyDetailPage(
                        //       productId: item.productId,
                        //       price: "${item.sellPrice}",
                        //       isActive:true,
                        //     ));
                        //     },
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
