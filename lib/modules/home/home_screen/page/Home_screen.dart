import 'package:Galleria/core/common/toaster.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/modules/auctions/upcoming_auctions/upcoming_auction_screen/upcoming_auction_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/common/dimensions.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/launcher/app_launcher.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../../core/widgets/filter_bottom_sheet.dart';
import '../../../auctions/live_auction/live_auction_all/live_auction_all.dart';
import '../../../auctions/live_auction/live_auction_screen/live_auction_screen.dart';
import '../../../auctions/past_auction/past_auction_all/past_auction_all.dart';
import '../../../auctions/provider/auction_provider.dart';
import '../../../auctions/upcoming_auctions/upcoming_auction_all/upcoming_auction_all.dart';
import '../../../authentication/hive_local_storage/cart_item.dart';
import '../../../bag/your_bag/your_bag.dart';
import '../../../buy_now/detail_page/buyDetail_page.dart';
import '../../../buy_now/provider/buy_now_provider.dart';
import '../../../buy_now/view_all/buy_now.dart';
import '../../../category/all_category/all_category.dart';
import '../../../category/category_product.dart';
import '../../../category/provider/category_provider.dart';
import '../../../profile/favourites/provider/favourite_provider.dart';
import '../../../profile/profile_section/provider/profile_provider.dart';
import '../../../profile/profile_section/screen/profile_screen.dart';
import '../../../sell_with_us/sell/sell_screen.dart';
import '../../notification_screen/page/notification_screen.dart';
import '../../search_screen/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isGuestUser = false;

  final cartBox = Hive.box<CartItem>('cartBox');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        isGuestUser = prefs.getBool(PrefKeys.isGuestUser) ?? false;
      });
      if (!isGuestUser) {
        context.read<ProfileProvider>().fetchProfile(context);
      }

      _refreshData();
    });
  }

  bool _isNavigating = false;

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

  void subCategorySheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.50,
      builder: (controller) => SubCategorySheet(
        scrollController: controller,
      ),
    );
  }

  void _refreshData() {
    final auctionProvider = context.read<AuctionProvider>();

    auctionProvider.fetchAuctions("live");
    auctionProvider.fetchAuctions("upcoming");
    auctionProvider.fetchAuctions("past");

    context.read<BuyNowProvider>().fetchBuyNowList();
    context.read<FavouriteProvider>().fetchFavourites(context);
    context.read<BuyNowCategoryProvider>().fetchCategories();
  }

  DateTime? _lastBackPressed;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        final now = DateTime.now();

        if (_lastBackPressed == null ||
            now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ToastUtil.showErrorToast("Press back again to exit");
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: appWhite,
        appBar: AppBar(
          backgroundColor: appWhite,
          surfaceTintColor: appWhite,
          elevation: 2,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: isGuestUser
              ? _guestHeader()
              : Consumer<ProfileProvider>(
                  builder: (context, profileProvider, _) {
                    final profile = profileProvider.profile;
                    return Row(
                      children: [
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            changeScreen(context, ProfileScreen());
                          },
                          child: CircleAvatar(
                            radius: 18,
                            backgroundImage: profile?.profilePhoto != null &&
                                    profile!.profilePhoto!.isNotEmpty
                                ? NetworkImage(profile.profilePhoto!)
                                : const AssetImage(AppAssets.userColor)
                                    as ImageProvider,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: themeBlack,
                                    fontFamily: AppFonts.helvetica
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Hello ",
                                  ),
                                  TextSpan(
                                    text: profileProvider.isLoading
                                        ? "Loading..."
                                        : "${profile?.fullName ?? "User"} 👋",
                                    style: const TextStyle(
                                        fontSize: 15,
                                      fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w700,
                                        color: themeBlack,
                                        fontFamily: AppFonts.helvetica
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const HeightGap(gap: 0.0010),
                            const Text(
                              'Let’s Make a Bid!',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w400,
                                  color: themeBlack,
                                  fontFamily: AppFonts.helvetica
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () {
                      if (isGuestUser) {
                        showLoginRequiredDialog(context);
                      } else {
                        changeScreen(context, const YourBag());
                      }
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: Image.asset(AppAssets.cart, height: 24, width: 24),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      if (isGuestUser) {
                        showLoginRequiredDialog(context);
                      } else {
                        changeScreen(context, const NotificationScreen());
                      }
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color:primaryColor,
                        shape: BoxShape.circle
                      ),child: Center(child: Image.asset(AppAssets.notificationIcon, height: 24, width: 24)),
                    )

                  ),
                ],
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          color: appWhite,
          backgroundColor: themeBlack,
          onRefresh: () async {
            _refreshData();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              child: Column(
                children: [
                  SearchFilterRow(
                    readOnly: true,
                    onTap: () {
                      changeScreen(context, const SearchScreen());
                    },
                    onFilterTap: () {
                      if (isGuestUser) {
                        showLoginRequiredDialog(context);
                      } else {
                        openFilterBottomSheet(context);
                      }
                    },
                  ),
                  Consumer<AuctionProvider>(
                    builder: (context, provider, _) {
                      final auctions = provider.liveAuctions;
                      final isLoading = provider.isLoadingLive;

                      if (!isLoading && auctions.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const HeightGap(gap: 0.015),
                          TitleActionRow(
                            title: "Live Auctions",
                            actionText: "View All",
                            onActionTap: () {
                              changeScreen(context, const LiveAuctionAll());
                              _refreshData();
                            },
                          ),
                          CommonCarouselSection(
                            sectionTitle: "Live Auctions",
                            isLoading: isLoading,
                            auctions: auctions,
                            onAuctionTap: (auction) {
                              context
                                  .read<AuctionProvider>()
                                  .fetchProductsByAuction(auction.id);
                              changeScreen(
                                context,
                                LiveAuctions(
                                  auctionId: auction.id,
                                  banner: auction.auctionImage,
                                  endDate: auction.endDate,
                                  youtubeUrl: auction.streamURL,
                                  favouriteStatus: auction.isFavourite,
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  Consumer<AuctionProvider>(
                    builder: (context, provider, _) {
                      final auctions = provider.upcomingAuctions;
                      final isLoading = provider.isLoadingUpcoming;

                      if (!isLoading && auctions.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const HeightGap(gap: 0.015),
                          TitleActionRow(
                            title: "Upcoming Auctions",
                            actionText: "View All",
                            onActionTap: () {
                              changeScreen(context, const UpcomingAuctionAll());
                            },
                          ),
                          CommonCarouselSection(
                            sectionTitle: "Upcoming Auctions",
                            isLoading: isLoading,
                            auctions: auctions,
                            onAuctionTap: (auction) {
                              context
                                  .read<AuctionProvider>()
                                  .fetchProductsByAuction(auction.id);

                              changeScreen(
                                context,
                                UpcomingAuctionScreen(
                                  appBarTitle: "Upcoming Auctions",
                                  auctionId: auction.id,
                                  banner: auction.auctionImage,
                                  endDate: auction.endDate,
                                  startDate: auction.startDate,
                                  youtubeUrl: auction.streamURL,
                                  favouriteStatus: auction.isFavourite,
                                ),
                              );
                              _refreshData();
                            },
                          ),
                          const HeightGap(gap: 0.020),
                        ],
                      );
                    },
                  ),
                  const HeightGap(gap: 0.020),
                  Consumer<AuctionProvider>(
                    builder: (context, provider, _) {
                      final auctions = provider.pastAuctions;
                      final isLoading = provider.isLoadingLive;
                      if (!isLoading && auctions.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleActionRow(
                            title: "Past Auctions",
                            actionText: "View All",
                            onActionTap: () {
                              changeScreen(context, const PastAuctionAll());
                            },
                          ),
                          CommonCarouselSection(
                            sectionTitle: "Past Auctions",
                            isLoading: isLoading,
                            auctions: auctions,
                            showTime: false,
                            onAuctionTap: (auction) {
                              context
                                  .read<AuctionProvider>()
                                  .fetchProductsByAuction(auction.id);

                              changeScreen(
                                context,
                                UpcomingAuctionScreen(
                                  appBarTitle: "Past Auctions",
                                  auctionId: auction.id,
                                  banner: auction.auctionImage,
                                  endDate: auction.endDate,
                                  youtubeUrl: auction.streamURL,
                                ),
                              );
                              _refreshData();
                            },
                          ),
                        ],
                      );
                    },
                  ),
                  const HeightGap(gap: 0.020),
                  TitleActionRow(
                    title: "Buy Now",
                    actionText: "View All",
                    onActionTap: () {
                      changeScreen(context, BuyNow());
                    },
                  ),
                  const HeightGap(gap: 0.010),
                  Consumer<BuyNowProvider>(builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return SizedBox(
                        height: 285,
                        child: Center(child: _buildShimmer()),
                      );
                    }
                    if (provider.errorMessage != null) {
                      return SizedBox(
                        height: 285,
                        child: Center(child: Text(provider.errorMessage!)),
                      );
                    }
                    if (provider.buyNowList.isEmpty) {
                      return const SizedBox(
                        height: 285,
                        child:
                            Center(child: Text("No Buy Now items available")),
                      );
                    }

                    final favProvider = context.watch<FavouriteProvider>();

                    return ValueListenableBuilder(
                      valueListenable:
                          Hive.box<CartItem>('cartBox').listenable(),
                      builder: (context, Box<CartItem> cartBox, _) {
                        return SizedBox(
                          height: 285,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemCount: provider.buyNowList.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final item = provider.buyNowList[index];
                              bool isAdded = cartBox.values
                                  .any((e) => e.productId == item.id);

                              bool isFav = favProvider.favouriteModel?.data
                                      .any((e) => e.product.id == item.id) ??
                                  false;

                              return CommonItemCard(
                                image: item.productPhotos.isNotEmpty
                                    ? item.productPhotos.first
                                    : AppAssets.fruitBasket,
                                title: item.productName,
                                label: "Price",
                                amount: "${item.sellPrice} INR",
                                buttonText: !item.isActive
                                    ? "Unavailable"
                                    : isAdded
                                        ? "Go to Bag"
                                        : "Buy Now",
                                isDisabled: !item.isActive,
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
                                onTap: () {
                                  changeScreen(
                                      context,
                                      BuyDetailPage(
                                        productId: item.id,
                                        price: "${item.sellPrice}",
                                        isActive: item.isActive,
                                      ));
                                  _refreshData();
                                },
                                onButtonTap: () {
                                  if (isGuestUser) {
                                    showLoginRequiredDialog(context);
                                  } else {
                                    if (!item.isActive) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                "This product is unavailable")),
                                      );
                                      return;
                                    }

                                    if (!isAdded) {
                                      openDeliveryBottomSheet(context, item);
                                    }

                                    if (!isAdded) {
                                      cartBox.add(
                                        CartItem(
                                            productId: item.id,
                                            name: item.productName,
                                            price: "${item.sellPrice}",
                                            photo: item.productPhotos.isNotEmpty
                                                ? item.productPhotos.first
                                                : "",
                                            deliveryType: "delivery"),
                                      );

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text("Added to bag")),
                                      );
                                    } else {
                                      changeScreen(context, const YourBag());
                                    }
                                  }
                                },
                              );
                            },
                          ),
                        );
                      },
                    );
                  }),
                  const HeightGap(gap: 0.020),
                  TitleActionRow(
                    title: "Categories",
                    actionText: "View All",
                    onActionTap: () {
                      changeScreen(context, AllCategory());
                    },
                  ),
                  const HeightGap(gap: 0.010),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Consumer<BuyNowCategoryProvider>(
                        builder: (context, provider, _) {
                      if (provider.categoryLoading) {
                        return _buildShimmer();
                      }

                      if (provider.categories.isEmpty) {
                        return const Center(child: Text("No categories found"));
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: provider.categories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 10,
                                mainAxisExtent: 215),
                        itemBuilder: (context, index) {
                          final category = provider.categories[index];
                          return CommonCategoryCard(
                              image: category.categoryLogo,
                              title: category.categoryName,
                              label: "${category.totalItems} items",
                              onTap: () async {
                                if (_isNavigating) return;
                                _isNavigating = true;

                                final provider =
                                    context.read<BuyNowCategoryProvider>();

                                await provider
                                    .fetchSubCategories(category.categoryId);

                                if (provider.subCategories.isNotEmpty) {
                                  subCategorySheet(context);
                                } else {
                                  changeScreen(
                                    context,
                                    CategoryProduct(
                                      subCategoryName: category.categoryName,
                                      subCategoryId: "",
                                      categoryId: category.categoryId,
                                    ),
                                  );
                                }

                                _isNavigating = false;
                              });
                        },
                      );
                    }),
                  ),
                  const HeightGap(gap: 0.020),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: AppButton(
                      backgroundColor: primaryColor,
                      textColor: themeBlack,
                      text: "Sell item with us",
                      height: 40,
                      onTap: () {
                        if (isGuestUser) {
                          showLoginRequiredDialog(context);
                        } else {
                          changeScreen(context, SellScreen());
                        }
                      },
                    ),
                  ),
                  const HeightGap(gap: 0.020),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            shimmerBox(
              height: 180,
              radius: BorderRadius.circular(8),
            ),
            const HeightGap(gap: 0.012),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: shimmerBox(height: 16),
                ),
                const SizedBox(width: 12),
                shimmerBox(height: 14, width: 50),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget shimmerBox({
    double height = 12,
    double width = double.infinity,
    BorderRadius? radius,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius ?? BorderRadius.circular(6),
      ),
    );
  }

  Widget _guestHeader() {
    return Row(
      children: [
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            showLoginRequiredDialog(context);
          },
          child: const CircleAvatar(
            radius: 18,
            backgroundImage: AssetImage(AppAssets.userColor),
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Hello Guest 👋",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            Text(
              "Sign in to place bids",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void openDeliveryBottomSheet(BuildContext context, dynamic item) async {
    int selectedDeliveryIndex = -1;

    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt("delivery_option");

    if (savedIndex != null) {
      selectedDeliveryIndex = savedIndex;
    }

    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DeliveryOptionSection(
                    selectedIndex: selectedDeliveryIndex,
                    onChanged: (index) async {
                      setModalState(() {
                        selectedDeliveryIndex = index;
                      });

                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setInt("delivery_option", index);
                    },
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: "Continue",
                    onTap: selectedDeliveryIndex == -1
                        ? null
                        : () {
                            final cartBox = Hive.box<CartItem>('cartBox');

                            bool isAdded = cartBox.values
                                .any((e) => e.productId == item.id);

                            if (!isAdded) {
                              cartBox.add(
                                CartItem(
                                  productId: item.id,
                                  name: item.productName,
                                  price: "${item.sellPrice}",
                                  photo: item.productPhotos.isNotEmpty
                                      ? item.productPhotos.first
                                      : "",
                                  deliveryType: selectedDeliveryIndex == 0
                                      ? "pickup"
                                      : "delivery",
                                ),
                              );

                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Added to bag")),
                              );
                            } else {
                              Navigator.pop(context);
                              changeScreen(context, const YourBag());
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
