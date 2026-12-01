import 'package:Galleria/core/common/dimensions.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:Galleria/core/common/toaster.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/modules/category/provider/buy_now_category_provider.dart';
import 'package:Galleria/modules/profile/favourites/provider/favourite_provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/utils/is_login.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../bottomsheet/open_filter_bottom_sheet.dart';
import '../../search_screen/search_screen.dart';
import '../widget/buy_now_section.dart';
import '../widget/category_section.dart';
import '../widget/home_app_bar.dart';
import '../widget/live_auction_section.dart';
import '../widget/past_auction_section.dart';
import '../widget/sell_with_us_section.dart';
import '../widget/upcoming_auction_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Duration _exitDuration = Duration(seconds: 2);
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();

    runAfterBuild(()async{
      await _refreshData();
    });

  }

  Future<void> _refreshData() async {
    if (!mounted) return;

    final auctionProviders = auctionProvider();
    final futures = <Future<void>>[
      auctionProviders.fetchAuctions('live'),
      auctionProviders.fetchAuctions('upcoming'),
      auctionProviders.fetchAuctions('past'),
      buyNowProvider().fetchHomeBuyNow(),
      buyNowCategoryProvider().fetchCategories(),
    ];

    if (AuthService.instance.isLoggedIn) {
        futures.add(context.read<FavouriteProvider>().fetchFavourites(),);
    }
    await Future.wait(futures);
  }


  void _handleBack() {
    final now = DateTime.now();

    if (_lastBackPressed != null &&
        now.difference(_lastBackPressed!) <= _exitDuration) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPressed = now;

    ToastUtil.showErrorToast('Press back again to exit',);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BuyNowCategoryProvider>(
      builder: (context,buyNowCategoryProvider,_) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;

            _handleBack();
          },
          child: Scaffold(
            backgroundColor: appWhite,
            appBar: HomeAppBar(
              isGuestUser: AuthService.instance.isGuestUser,
              onRequireLogin: requireLogin,
            ),

            body: RefreshIndicator(
              color: appWhite,
              backgroundColor: themeBlack,
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                  //   SearchFilterRow(
                  //   readOnly: true,
                  //   onTap: () { NavigationService.push(const SearchScreen(),);},
                  //   onFilterTap: () { openFilterBottomSheet();},
                  // ),
                      LiveAuctionSection(),
                      UpcomingAuctionSection(),
                      PastAuctionSection(),
                      BuyNowSection(),
                      HeightGap(gap: 0.01),
                      CategorySection(provider: buyNowCategoryProvider),
                      HeightGap(gap: 0.015),
                      SellWithUsSection(
                        isGuestUser: AuthService.instance.isGuestUser,
                        onRequireLogin: requireLogin,
                      ),
                      HeightGap(gap: 0.015),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
