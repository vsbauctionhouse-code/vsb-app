import 'dart:async';
import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/modules/Category/provider/category_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/common/navigation.dart';
import '../../core/constant/app_assets.dart';
import '../../core/constant/colors.dart';
import '../../core/widgets/Filter_BottomSheet.dart';
import '../../core/widgets/carousal_custom_cards widget.dart';
import '../../core/widgets/custom_appbar.dart';
import '../../core/widgets/customtext_fields.dart';
import '../../core/widgets/shimmer_effects.dart';
import '../Auctions/Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../Auctions/deposit/provider/currentBid_provider.dart';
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

                    final favProvider = context.watch<FavouriteProvider>();

                    return Column(
                      children: [
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: provider.productData.buyNow.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 10,
                              mainAxisExtent: 214
                          ),

                          itemBuilder: (context, index) {
                            final item = provider.productData.buyNow[index];
                            bool isFav = favProvider.favouriteModel?.data
                                .any((e) => e.product.id == item.id) ??false;
                            return BuyNowCard(
                              image:item.productPhotos.isNotEmpty
                                  ? item.productPhotos.first
                                  : AppAssets.imageNotFound,
                              timerText: "",
                              isFavourite: isFav,
                              onFavouriteTap: () {
                                if (isGuestUser) {
                                  showLoginRequiredDialog(context);
                                } else {
                                  favProvider.toggleFavourite(
                                    context: context,
                                    productId: item.id,
                                    isFav: isFav,
                                  );
                                }
                              },
                              title: item.productName,
                              estimate: "Price",
                              estAmount: "${item.sellPrice} INR",
                              onTap: () {
                                changeScreen(context, BuyDetailPage(
                                  productId: item.id,
                                  price: "${item.sellPrice}",
                                  isActive:item.isActive,
                                ));
                              },
                            );
                            },
                        ),

                        HeightGap(gap: 0.01),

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

                            return ChangeNotifierProvider(
                              create: (_) => CurrentBidProvider()
                                ..fetchCurrentBid(
                                  auctionId: product.auctionId,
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
                                    amount: "${product.estimatePrice} INR",
                                    bidAmount: bidText,
                                    onTap: () {
                                      changeScreen(
                                        context,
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
                            );
                          },
                        ),

                        HeightGap(gap: 0.01),

                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.productData.others.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 255,
                          ),
                          itemBuilder: (context, index) {

                            final product = provider.productData.others[index];

                            return ChangeNotifierProvider(
                              create: (_) => CurrentBidProvider()
                                ..fetchCurrentBid(
                                  auctionId: product.auctionId,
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
                                    timerText: getTimeLeft(product.addedDate),
                                    title: product.productName,
                                    label: "Estimate Price",
                                    estimate: "Current Bid",
                                    amount: "${product.estimatePrice} INR",
                                    bidAmount: bidText,
                                    onTap: () {
                                      changeScreen(
                                        context,
                                        ItemDetailScreen(
                                          productId: product.id,
                                          auctionId: product.auctionId,
                                          auctionTime: formatDate(product.addedDate),
                                          activeStatus: false,
                                          others: false,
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
                  }),
            ],
          ),
        ),
      ),
    );
  }
}
