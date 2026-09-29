import 'dart:async';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:Galleria/core/widgets/custom_statusbar_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/services/storage_service.dart';
import '../../home/bottomsheet/filter_bottom_sheet.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../profile/favourites/provider/favourite_provider.dart';
import '../Detail_Page/buyDetail_page.dart';
import '../provider/buy_now_provider.dart';

class BuyNow extends StatefulWidget {
  const BuyNow({super.key});

  @override
  State<BuyNow> createState() => _BuyNowState();
}

class _BuyNowState extends State<BuyNow> {
  bool _isGuestUser = false;
  final  _storage  = StorageService.instance;
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    runAfterBuild(() {
      _loadGuestStatus();

      context.read<BuyNowProvider>().refreshBuyNowList();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;




    if (maxScroll - currentScroll <= 200) {
      final provider = context.read<BuyNowProvider>();
      if (provider.canLoadMore && !provider.buyNowListLoading && !provider.isLoading) {
        provider.loadMoreBuyNow();
      }
    }

  }

  Future<void> _loadGuestStatus() async {
    final value = await _storage.getBool(StorageKeys.isGuestUser);

    if (!mounted) return;

    if (_isGuestUser != (value ?? false)) {
      setState(() {
        _isGuestUser = value ?? false;
      });
    }
  }

  bool _requireLogin() {
    if (!_isGuestUser) {
      return false;
    }
    showLoginRequiredDialog();
    return true;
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
              child: FilterBottomSheet(
                scrollController: scrollController,
                isBuyNow: true,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      child: Scaffold(
        appBar: const CustomAppBar(title: "Buy Now"),
        backgroundColor: appWhite,
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10),
          child: Column(
            children: [
              Consumer<BuyNowProvider>(
                builder: (context, provider, _) {
                  return SearchFilterRow(
                    controller: provider.searchController,
                    onChanged: (value) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        provider.searchBuyNow();
                      });
                    },
                    onFilterTap: () {
                      openFilterBottomSheet(context);
                    },
                  );
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Consumer<BuyNowProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return buildBuyNowShimmer();
                    }

                    if (provider.errorMessage != null && provider.buyNowList.isEmpty) {
                      return Center(child: Text(provider.errorMessage!));
                    }

                    if (provider.buyNowList.isEmpty) {
                      return const Center(child: Text("No Buy Now items available"));
                    }

                    final favProvider = context.watch<FavouriteProvider>();

                    return SingleChildScrollView(
                      controller: _scrollController,
                      child:
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: provider.buyNowList.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: 215,
                                ),
                                itemBuilder: (context, index) {
                                  final item = provider.buyNowList[index];

                                  bool isFav = favProvider.favouriteModel?.data
                                      .any((e) => e.product.id == item.id) ??
                                      false;

                                  return BuyNowCard(
                                    image: item.productPhotos.isNotEmpty
                                        ? item.productPhotos.first
                                        : AppAssets.imageNotFound,
                                    timerText: "",
                                    isFavourite: isFav,

                                    onFavouriteTap: () {
                                      if (_requireLogin()) return;

                                      favProvider.toggleFavourite(
                                        context: context,
                                        productId: item.id,
                                        isFav: isFav,
                                      );
                                    },

                                    title: item.productName,
                                    estimate: "Price",
                                    estAmount: "${item.sellPrice} INR",

                                    onTap: () {
                                      NavigationService.push(
                                        BuyDetailPage(
                                          productId: item.id,
                                          price: "${item.sellPrice}",
                                          isActive: item.isActive,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),

                            if (provider.buyNowListLoading)
                              Padding(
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
        ),
      ),
    );
  }
}