import 'dart:io';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/modules/dashboard/provider/bottom_tabs_provider.dart';
import 'package:Galleria/modules/profile/address_book/provider/location_provider.dart';
import 'package:Galleria/socket/socket_service/socket_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/constant/app_fonts.dart';
import 'core/services/storage_service.dart';
import 'firebase_options.dart';
import 'package:Galleria/modules/Authentication/provider/auth_provider.dart';
import 'modules/Auctions/deposit/provider/bid_payment_provider.dart';
import 'modules/Auctions/deposit/provider/current_bid_provider.dart';
import 'modules/Auctions/deposit/provider/deposit_provider.dart';
import 'modules/Auctions/live_auction/bid_auction/provider/user_bid_provider.dart';
import 'modules/Auctions/provider/auction_provider.dart';
import 'modules/Auctions/provider/follow_provider.dart';
import 'modules/authentication/hive_local_storage/cart_item.dart';
import 'modules/bag/provider/cart_provider.dart';
import 'modules/buy_now/provider/buy_now_provider.dart';
import 'modules/category/provider/buy_now_category_provider.dart';
import 'modules/home/filter_result/provider/filter_provider.dart';
import 'modules/home/notification_screen/provider/notification_provider.dart';
import 'modules/home/search_screen/provider/search_provider.dart';
import 'modules/profile/address_book/provider/address_provider.dart';
import 'modules/profile/cms/provider/cms_provider.dart';
import 'modules/profile/favourites/provider/favourite_provider.dart';
import 'modules/profile/my_sell/provider/my_sell_provider.dart';
import 'modules/profile/profile_section/provider/profile_provider.dart';
import 'modules/sell_with_us/provider/sell_with_us_provider.dart';
import 'modules/splash/views/splash_screen.dart';

Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (kDebugMode) {
    print("Background Message: ${message.messageId}");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

  await Future.wait([
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
    Hive.initFlutter(),
    StorageService.instance.init(),
  ]);

  Hive.registerAdapter(CartItemAdapter());
  await Hive.openBox<CartItem>('cartBox');
  final socketService = SocketService();
  socketService.connect();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => BottomTabsProvider()),
        ChangeNotifierProvider(create: (context) => ProfileProvider()),
        ChangeNotifierProvider(create: (context) => AddressProvider()),
        ChangeNotifierProvider(create: (context) => AuctionProvider()),
        ChangeNotifierProvider(create: (context) => CurrentBidProvider()),
        ChangeNotifierProvider(create: (context) => DepositProvider()),
        ChangeNotifierProvider(create: (context) => BidPaymentProvider()),
        ChangeNotifierProvider(create: (context) => BuyNowProvider()),
        ChangeNotifierProvider(create: (context) => UserBidsProvider()),
        ChangeNotifierProvider(create: (context) => CMSProvider()),
        ChangeNotifierProvider(create: (context) => SellWithUsProvider()),
        ChangeNotifierProvider(create: (context) => MySellProvider()),
        ChangeNotifierProvider(create: (context) => FavouriteProvider()),
        ChangeNotifierProvider(create: (context) => BuyNowCategoryProvider()),
        ChangeNotifierProvider(create: (context) => FollowProvider()),
        ChangeNotifierProvider(create: (context) => FilterProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
        ChangeNotifierProvider(create: (context) => NotificationProvider()),
        ChangeNotifierProvider(create: (context) => ProductListProvider()),
        ChangeNotifierProvider(create: (context) => LocationProvider()),
      ],
      child: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: MaterialApp(
          navigatorKey: NavigationService.navigatorKey,
          title: 'VSB Auction House',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            scaffoldBackgroundColor: lightWhite,
            fontFamily: AppFonts.timesNewRoman,
          ),
          home: const SplashScreen(),
        ),
      ),
    ),
  );
}
