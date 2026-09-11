import 'dart:async';
import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/widgets/custom_text.dart';
import 'package:Galleria/modules/category/provider/buy_now_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/common/navigation.dart';
import '../../core/constant/app_assets.dart';
import '../../core/constant/colors.dart';
import '../../core/utils/is_login.dart';
import '../../core/utils/run_after_build.dart';
import '../home/bottomsheet/filter_bottom_sheet.dart';
import '../../core/widgets/carousel_custom_cards.dart';
import '../../core/widgets/custom_appbar.dart';
import '../../core/widgets/customtext_fields.dart';
import '../../core/widgets/shimmer_effects.dart';
import '../auctions/live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';
import '../auctions/deposit/provider/current_bid_provider.dart';
import '../buy_now/detail_page/buyDetail_page.dart';
import '../profile/favourites/provider/favourite_provider.dart';

class CategoryProduct extends StatefulWidget {
  final String subCategoryName;
  final String? subCategoryId;
  final String? categoryId;

  const CategoryProduct({
    super.key,
    required this.subCategoryName,
    this.subCategoryId,
    this.categoryId,
  });

  @override
  State<CategoryProduct> createState() => _CategoryProductState();
}

class _CategoryProductState extends State<CategoryProduct> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool isGuestUser = false;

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

    runAfterBuild(() async {
      buyNowCategoryProvider().fetchProducts(
        subCategoryId: widget.subCategoryId?.isNotEmpty == true ? widget.subCategoryId : null,
        categoryId: widget.categoryId,
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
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
                color: appWhite,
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
      appBar: CustomAppBar(title: widget.subCategoryName),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10),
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
                          categoryId: widget.categoryId,
                          search: value,
                        );
                  });
                },
                onFilterTap: () => openFilterBottomSheet(context),
              ),
              const SizedBox(height: 10),
              Consumer<BuyNowCategoryProvider>(
                builder: (context, provider, _) {
                  if (provider.productLoading) return buildCategoryGridShimmer();
                  final favProvider = context.watch<FavouriteProvider>();
                  final hasBuyNow = provider.productData.buyNow.isNotEmpty;
                  final hasAuction = provider.productData.auction.isNotEmpty;
                  final hasOthers = provider.productData.others.isNotEmpty;

                  if (!hasBuyNow && !hasAuction && !hasOthers) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child:
                      const Center(
                        child: Text(
                          "No Products Available",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      if(hasBuyNow)...[
                        HeightGap(gap: 0.005),
                        CustomText(text: 'By Now Products',fontSize: 13.5,color: themeBlack,fontWeight: FontWeight.w600,),

                        // Buy Now products
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: provider.productData.buyNow.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 215,
                          ),
                          itemBuilder: (context, index) {
                            final item = provider.productData.buyNow[index];
                            final isFav = favProvider.favouriteModel?.data
                                .any((e) => e.product.id == item.id) ??
                                false;
                            return BuyNowCard(
                              image: item.productPhotos.isNotEmpty
                                  ? item.productPhotos.first
                                  : AppAssets.imageNotFound,
                              timerText: "",
                              isFavourite: isFav,
                              onFavouriteTap: () {
                                if (requireLogin()) {
                                  return;
                                }
                                favProvider.toggleFavourite(
                                  context: context,
                                  productId: item.id,
                                  isFav: isFav,
                                );
                              },
                              title: item.productName,
                              estimate: "Price",
                              estAmount: "${item.sellPrice} INR",
                              onTap: () => changeScreen(
                                context,
                                BuyDetailPage(
                                  productId: item.id,
                                  price: "${item.sellPrice}",
                                  isActive: item.isActive,
                                ),
                              ),
                            );
                          },
                        ),
                      ],

                     if(hasAuction)...[

                      HeightGap(gap: 0.02),

                      CustomText(text: 'Auction Products',fontSize: 13.5,color: themeBlack,fontWeight: FontWeight.w600,),

                      HeightGap(gap: 0.01),

                      // Auction products
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.productData.auction.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 255,
                        ),
                        itemBuilder: (context, index) {
                          final product = provider.productData.auction[index];
                          return _CategoryBidCard(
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

                      if(hasOthers)...[

                      HeightGap(gap: 0.02),

                      CustomText(text: 'Others Products',fontSize: 13.5,color: themeBlack,fontWeight: FontWeight.w600,),

                      HeightGap(gap: 0.01),

                      // Others products
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.productData.others.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 226,
                        ),
                        itemBuilder: (context, index) {
                          final product = provider.productData.others[index];
                          return _CategoryBidCard(
                            key: ValueKey(product.id),
                            auctionId: product.auctionId,
                            productId: product.id,
                            image: product.productPhotos.isNotEmpty
                                ? product.productPhotos.first
                                : AppAssets.imageNotFound,
                            timerText: getTimeLeft(product.addedDate),
                            title: product.productName,
                            amount: "${product.estimatePrice} INR",
                            others: true,
                            onTap: () => changeScreen(context,
                              ItemDetailScreen(
                                productId: product.id,
                                auctionId: product.auctionId,
                                auctionTime: formatDate(product.addedDate),
                                activeStatus: false,
                                others: true,
                              ),
                            ),
                          );
                        },
                      ),
                      ],

                      HeightGap(gap: 0.01),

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

class _CategoryBidCard extends StatefulWidget {
  final String auctionId;
  final String productId;
  final String image;
  final String timerText;
  final String title;
  final String amount;
  final bool others;
  final VoidCallback onTap;

  const _CategoryBidCard({
    super.key,
    required this.auctionId,
    required this.productId,
    required this.image,
    required this.timerText,
    required this.title,
    required this.amount,
    required this.onTap,
    this.others=false
  });

  @override
  State<_CategoryBidCard> createState() => _CategoryBidCardState();
}

class _CategoryBidCardState extends State<_CategoryBidCard> {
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
            others: widget.others
          );
        },
      ),
    );
  }
}
