class ApiEndpoint {
 //  static const String baseUrl = 'https://api.vsbauctionhouse.online';
   static const String baseUrl = 'https://192.168.1.15:5006';
  //static const String baseUrl = '  https://meningococcic-nonperpetually-tabetha.ngrok-free.dev';
  //static const String baseUrl = 'https://sharpener-figment-mastiff.ngrok-free.dev';
  static const String imageUrl = '$baseUrl/uploads/';
  static const String apiBaseUrl = '$baseUrl/api/user';

  //! Authentication
  static const String login = '$apiBaseUrl/login';
  static const String signup = '$apiBaseUrl/signup';
  static const String otpVerify = '$apiBaseUrl/verify-otp';
  static const String saveFcmToken = '$apiBaseUrl/save-fcm-token';

  //! Profile
  static const String userProfile = '$apiBaseUrl/profile-details';
  static const String updateProfile = '$apiBaseUrl/update-profile';

  //! Address
  static const String userAddress = '$apiBaseUrl/user-address';
  static const String addAddress = '$apiBaseUrl/add-address';
  static const String editAddress = '$apiBaseUrl/edit-address';
  static const String deleteAddress = '$apiBaseUrl/delete-address';

  //! Auctions
  static const String auctionList = '$apiBaseUrl/auction-list';
  static const String productsByAuction = '$apiBaseUrl/products-by-auction';
  static const String lotsByAuction = '$apiBaseUrl/lots-by-auction';
  static const String productDetails = '$apiBaseUrl/product-details';
  static const String lotDetails = '$apiBaseUrl/lot-details';
  static const String bidHistory = '$apiBaseUrl/history';
  static const String auctionFilter = '$apiBaseUrl/auction-filter';
  static const String followAuction = '$apiBaseUrl/follow-auction';
  static const String userAuctionIds = '$apiBaseUrl/auctionIds';

  //! Deposit & Bidding
  static const String depositDetails = '$apiBaseUrl/deposit-details';
  static const String orderDeposit = '$apiBaseUrl/create-order-deposit';
  static const String verifyDeposit = '$apiBaseUrl/verify-payment-deposit';
  static const String createOrder = '$apiBaseUrl/place-bid';
  static const String verifyPayment = '$apiBaseUrl/verify-payment';
  static const String currentBid = '$apiBaseUrl/current-bid';
  static const String userBids = '$apiBaseUrl/user-bids';

  //! Buy Now
  static const String buyNow = '$apiBaseUrl/buy-now';
  static const String purchaseBuyNow = '$apiBaseUrl/purchase-buy-now';
  static const String verifyOrder = '$apiBaseUrl/verify-order';
  static const String updateCart = '$apiBaseUrl/update-cart';

  //! Category
  static const String category = '$apiBaseUrl/category';
  static const String subCategory = '$apiBaseUrl/sub-category';
  static const String buyNowCategory = '$apiBaseUrl/master-category';
  static const String buyNowSubCategory = '$apiBaseUrl/master-subCategory';
  static const String buyNowProducts = '$apiBaseUrl/master-products';
  static const String productList = '$apiBaseUrl/product-list';

  //! Favourites & Follow
  static const String favouriteProducts = '$apiBaseUrl/favourite-products';
  static const String addFavourite = '$apiBaseUrl/add-favourite';
  static const String removeFavourite = '$apiBaseUrl/remove-favourite';
  static const String followList = '$apiBaseUrl/follow-list';
  static const String follow = '$apiBaseUrl/follow';

  //! Sell With Us
  static const String addUserProduct = '$apiBaseUrl/add-user-product';
  static const String listDetail = '$apiBaseUrl/list-detail';

  //! CMS
  static const String faq = '$apiBaseUrl/faq';
  static const String aboutUs = '$apiBaseUrl/about-us';
  static const String termsCondition = '$apiBaseUrl/terms-and-condition';
  static const String privacyPolicy = '$apiBaseUrl/privacy-and-policy';
  static const String purchaseHistory = '$apiBaseUrl/purchase-history';


  //! Search & Filter
  static const String filter = '$apiBaseUrl/filter';

  //! Notifications
  static const String userNotifications = '$apiBaseUrl/notification';
}
