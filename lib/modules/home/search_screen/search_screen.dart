import 'dart:async';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/modules/home/search_screen/provider/search_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../auctions/deposit/provider/current_bid_provider.dart';
import '../../auctions/live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';
import '../../buy_now/detail_page/buyDetail_page.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.isTab = false});
  final bool isTab;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    runAfterBuild(() async {
      await productListProvider().refreshProducts();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      final provider = context.read<ProductListProvider>();
      if (provider.canLoadMore &&
          !provider.isListLoading &&
          !provider.isLoading) {
        provider.loadMoreProducts(search: _searchController.text);
      }
    }
  }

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
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Search",
        onBack: () {
          if (widget.isTab) {
            bottomTabsProvider().currentIndex = 0;
          } else {
            NavigationService.pop();
          }
        },
      ),
      backgroundColor: appWhite,
      body: Consumer<ProductListProvider>(
        builder: (context, provider, _) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Column(
              children: [
                SearchFilterRow(
                  controller: _searchController,
                  onChanged: (value) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 500), () {
                      provider.refreshProducts(search: value);
                    });
                  },
                ),
                const HeightGap(gap: 0.015),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (provider.isLoading) {
                        return buildCategoryGridShimmer();
                      }

                      if (provider.error != null &&
                          provider.products.isEmpty &&
                          provider.productsAuctions.isEmpty) {
                        return Center(
                          child: Text(
                            provider.error!,
                            style: const TextStyle(color: themeRed),
                          ),
                        );
                      }

                      if (provider.products.isEmpty &&
                          provider.productsAuctions.isEmpty) {
                        return const Center(
                          child: Text("No items found", style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        controller: _scrollController,
                        child: Column(
                          children: [
                            if (provider.products.isNotEmpty) ...[
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: provider.products.length,
                                gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: 215,
                                ),
                                itemBuilder: (context, index) {
                                  final product = provider.products[index];
                                  return BuyNowCard(
                                    image: product.productPhoto.isNotEmpty
                                        ? product.productPhoto.first
                                        : AppAssets.imageNotFound,
                                    timerText: "",
                                    title: product.productName,
                                    estimate: "Price",
                                    estAmount: "${product.sellPrice ?? 0} INR",
                                    onTap: () => changeScreen(
                                      context,
                                      BuyDetailPage(
                                        productId: product.productId,
                                        price: "${product.sellPrice}",
                                        isActive: product.isActive,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (provider.productsAuctions.isNotEmpty) ...[
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: provider.productsAuctions.length,
                                gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: 255,
                                ),
                                itemBuilder: (context, index) {
                                  final product =
                                  provider.productsAuctions[index];
                                  return _SearchBidCard(
                                    key: ValueKey(product.productId),
                                    auctionId: product.auctionId ?? "",
                                    productId: product.productId,
                                    image: product.productPhoto.isNotEmpty
                                        ? product.productPhoto.first
                                        : AppAssets.imageNotFound,
                                    timerText: getTimeLeft(product.endDate),
                                    title: product.productName,
                                    amount:
                                    "${product.estimatePrice ?? 0} INR",
                                    onTap: () => changeScreen(
                                      context,
                                      ItemDetailScreen(
                                        productId: product.productId,
                                        auctionId: product.auctionId ?? "",
                                        auctionTime:
                                        formatDate(product.endDate),
                                        activeStatus: product.isActive,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                            if (provider.isListLoading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.0),
                                child: Center(
                                  child: CustomProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SearchBidCard extends StatefulWidget {
  final String auctionId;
  final String productId;
  final String image;
  final String timerText;
  final String title;
  final String amount;
  final VoidCallback onTap;

  const _SearchBidCard({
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
  State<_SearchBidCard> createState() => _SearchBidCardState();
}

class _SearchBidCardState extends State<_SearchBidCard> {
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
              ? '' : bidProvider.errorMessage != null ? '0 INR' : '${bidProvider.currentBid} INR';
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