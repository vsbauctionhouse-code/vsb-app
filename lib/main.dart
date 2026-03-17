import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/Launcher/app_launcher.dart';
import 'core/constant/app_fonts.dart';
import 'modules/Auctions/Live_Auction/Bid_Auction/provider/userBid_provider.dart';
import 'modules/Auctions/deposit/provider/bidPayment_Provider.dart';
import 'modules/Auctions/deposit/provider/currentBid_provider.dart';
import 'modules/Auctions/deposit/provider/deposit_provider.dart';
import 'modules/Auctions/provider/auction_provider.dart';
import 'modules/Auctions/provider/follow_provider.dart';
import 'modules/Authentication/cart_item.dart';
import 'modules/Authentication/provider/auth_provider.dart';
import 'modules/Buy Now/provider/buyNow_provider.dart';
import 'modules/Category/provider/category_provider.dart';
import 'modules/Profile/Address Book/provider/address_provider.dart';
import 'modules/Profile/CMS/provider/cms_provider.dart';
import 'modules/Profile/Favourites/provider/favourite_provider.dart';
import 'modules/Profile/Profile/provider/profile_provider.dart';
import 'modules/home/filter_result/provider/filter_provider.dart';
import 'modules/sell_with_us/provider/sellWithUs_Provider.dart';
import 'modules/splash/views/splash_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(CartItemAdapter());

  await Hive.openBox<CartItem>('cartBox');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => ProfileProvider()),
        ChangeNotifierProvider(create: (context) => AddressProvider()),
        ChangeNotifierProvider(create: (context) => AuctionProvider()),
        ChangeNotifierProvider(create: (context) => DepositProvider()),
        ChangeNotifierProvider(create: (context) => BidPaymentProvider()),
        ChangeNotifierProvider(create: (context) => CurrentBidProvider()),
        ChangeNotifierProvider(create: (context) => BuyNowProvider()),
        ChangeNotifierProvider(create: (context) => UserBidsProvider()),
        ChangeNotifierProvider(create: (context) => CMSProvider()),
        ChangeNotifierProvider(create: (context) => SellWithUsProvider()),
        ChangeNotifierProvider(create: (context) => FavouriteProvider()),
        ChangeNotifierProvider(create: (context) => BuyNowCategoryProvider()),
        ChangeNotifierProvider(create: (context) => FollowProvider()),
        ChangeNotifierProvider(create: (context) => FilterProvider())
      ],
      child: SafeArea(
        top: false,
        bottom: true,
        child: MaterialApp(
          title: 'Galleria',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: AppFonts.timesNewRoman,),
          home: AppLauncher(),
          // home: const SplashScreen(),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: AppFonts.timesNewRoman,),
      home: const SplashScreen(),
    );
  }
}
