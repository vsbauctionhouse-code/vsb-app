import 'dart:async';

import 'package:Galleria/modules/home/search%20screen/provider/search_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../Auctions/Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';
import '../../Auctions/deposit/provider/currentBid_provider.dart';
import '../../Buy Now/Detail_Page/buyDetail_page.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductListProvider>().fetchProducts();
    });
  }

  String getTimeLeft(DateTime? endDate) {
    if (endDate == null) return "";

    final now = DateTime.now();
    final istEndDate = endDate.toLocal(); // ✅ convert to IST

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
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: const CustomAppBar(
          title: "Search",
        ),
        backgroundColor: appWhite,

      body: Consumer<ProductListProvider>(
        builder: (context, provider, _) {

          final products = provider.products;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Column(
                children: [

                  SearchFilterRow(
                    controller: _searchController,
                    onChanged: (value) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();

                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        context.read<ProductListProvider>().fetchProducts(
                          search: value,
                        );
                      });
                    },
                  ),

                  const HeightGap(gap: 0.015),

                  if (provider.isLoading)
                    buildCategoryGridShimmer()


                  else if (provider.error != null)
                    Center(
                      child: Text(
                        provider.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )


                    else
                    ...[  GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: products.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 215,
                        ),
                        itemBuilder: (context, index) {

                          final product = products[index];

                            return BuyNowCard(
                              image: product.productPhoto.isNotEmpty
                                  ? product.productPhoto.first
                                  : AppAssets.imageNotFound,
                              timerText: "",
                              // isFavourite: false,
                              title: product.productName,
                              estimate: "Price",
                              estAmount: "${product.sellPrice ?? 0} INR",
                              onTap: () {
                                changeScreen(
                                  context,
                                  BuyDetailPage(
                                    productId: product.productId,
                                    price: "${product.sellPrice}",
                                    isActive: product.isActive,
                                  ),
                                );
                              },
                            );


                        },
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.productsAuctions.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 255,
                        ),
                        itemBuilder: (context, index) {

                          final product = provider.productsAuctions[index];


                          return ChangeNotifierProvider(
                            create: (_) => CurrentBidProvider()
                              ..fetchCurrentBid(
                                auctionId: product.auctionId ?? "",
                                productId: product.productId,
                              ),
                            child: Consumer<CurrentBidProvider>(
                              builder: (context, bidProvider, _) {

                                final bidText = bidProvider.isLoading
                                    ? ""
                                    : bidProvider.errorMessage != null
                                    ? "0 INR"
                                    : "${bidProvider.currentBid} INR";

                                return CommonFilterCard(
                                  image: product.productPhoto.isNotEmpty
                                      ? product.productPhoto.first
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
                                        productId: product.productId,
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

                    ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}