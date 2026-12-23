import 'package:Galleria/modules/profile/address_book/provider/location_provider.dart';
import 'package:Galleria/modules/dashboard/provider/bottom_tabs_provider.dart';
import 'package:provider/provider.dart';
import '../services/navigation_service.dart';
import 'package:Galleria/modules/Authentication/provider/auth_provider.dart';
import '../../modules/Auctions/provider/auction_provider.dart';
import '../../modules/Auctions/provider/follow_provider.dart';
import '../../modules/Auctions/deposit/provider/deposit_provider.dart';
import '../../modules/Auctions/deposit/provider/bid_payment_provider.dart';
import '../../modules/Auctions/live_auction/bid_auction/provider/user_bid_provider.dart';
import '../../modules/buy_now/provider/buy_now_provider.dart';
import '../../modules/category/provider/buy_now_category_provider.dart';
import '../../modules/profile/address_book/provider/address_provider.dart';
import '../../modules/profile/cms/provider/cms_provider.dart';
import '../../modules/profile/favourites/provider/favourite_provider.dart';
import '../../modules/profile/my_sell/provider/my_sell_provider.dart';
import '../../modules/profile/profile_section/provider/profile_provider.dart';
import '../../modules/home/filter_result/provider/filter_provider.dart';
import '../../modules/home/notification_screen/provider/notification_provider.dart';
import '../../modules/home/search_screen/provider/search_provider.dart';
import '../../modules/sell_with_us/provider/sell_with_us_provider.dart';
import '../../modules/bag/provider/cart_provider.dart';

AuthProvider authProvider() =>
    Provider.of<AuthProvider>(NavigationService.context!, listen: false);

AuthProvider? authProviderOrNull() {
  final ctx = NavigationService.context;
  if (ctx == null) return null;
  try {
    return Provider.of<AuthProvider>(ctx, listen: false);
  } catch (_) {
    return null;
  }
}

ProfileProvider profileProvider() =>
    Provider.of<ProfileProvider>(NavigationService.context!, listen: false);

AddressProvider addressProvider() =>
    Provider.of<AddressProvider>(NavigationService.context!, listen: false);

AuctionProvider auctionProvider() =>
    Provider.of<AuctionProvider>(NavigationService.context!, listen: false);

DepositProvider depositProvider() =>
    Provider.of<DepositProvider>(NavigationService.context!, listen: false);

BidPaymentProvider bidPaymentProvider() =>
    Provider.of<BidPaymentProvider>(NavigationService.context!, listen: false);

UserBidsProvider userBidsProvider() =>
    Provider.of<UserBidsProvider>(NavigationService.context!, listen: false);

BuyNowProvider buyNowProvider() =>
    Provider.of<BuyNowProvider>(NavigationService.context!, listen: false);

BuyNowCategoryProvider buyNowCategoryProvider() =>
    Provider.of<BuyNowCategoryProvider>(NavigationService.context!, listen: false);

// CategoryProvider categoryProvider() =>
//     Provider.of<CategoryProvider>(NavigationService.context!, listen: false);

CMSProvider cmsProvider() =>
    Provider.of<CMSProvider>(NavigationService.context!, listen: false);

SellWithUsProvider sellWithUsProvider() =>
    Provider.of<SellWithUsProvider>(NavigationService.context!, listen: false);

MySellProvider mySellProvider() =>
    Provider.of<MySellProvider>(NavigationService.context!, listen: false);

FavouriteProvider favouriteProvider() =>
    Provider.of<FavouriteProvider>(NavigationService.context!, listen: false);

FollowProvider followProvider() =>
    Provider.of<FollowProvider>(NavigationService.context!, listen: false);

FilterProvider filterProvider() =>
    Provider.of<FilterProvider>(NavigationService.context!, listen: false);

CartProvider cartProvider() =>
    Provider.of<CartProvider>(NavigationService.context!, listen: false);

NotificationProvider notificationProvider() =>
    Provider.of<NotificationProvider>(NavigationService.context!, listen: false);

ProductListProvider productListProvider() =>
    Provider.of<ProductListProvider>(NavigationService.context!, listen: false);

BottomTabsProvider bottomTabsProvider() =>
    Provider.of<BottomTabsProvider>(NavigationService.context!, listen: false);

LocationProvider locationProvider() =>
    Provider.of<LocationProvider>(NavigationService.context!, listen: false);
