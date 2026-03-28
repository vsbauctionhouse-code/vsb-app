class ApiConstants {
   // static const String baseUrl = 'http://192.168.1.28:5000';
   static const String baseUrl = 'https://vsb.youdoyou.cloud';
  static const String imageUrl = '$baseUrl/uploads/';
  static const String apiBaseUrl = '$baseUrl/api/user';

  //! Authentication
  static const login = '$apiBaseUrl/login';
  static const signup = '$apiBaseUrl/signup';
  static const otpVerify = '$apiBaseUrl/verify-otp';
  static const userProfile ='$apiBaseUrl/profile-details';
  static const updateProfile ='$apiBaseUrl/update-profile';
  static const userAddress ='$apiBaseUrl/user-address';
  static const addAddress ='$apiBaseUrl/add-address';
  static const auctionList ='$apiBaseUrl/auction-list';
  static const productsByAuction ='$apiBaseUrl/products-by-auction';
  static const lotsByAuction ='$apiBaseUrl/lots-by-auction';
  static const productDetails ='$apiBaseUrl/product-details';
  static const lotDetails = '$apiBaseUrl/lot-details';
  static const depositDetails = '$apiBaseUrl/deposit-details';
  static const orderDeposit = '$apiBaseUrl/create-order-deposit';
  static const verifyDeposit = '$apiBaseUrl/verify-payment-deposit';
  static const createOrder = '$apiBaseUrl/place-bid';
  static const verifyPayment ='$apiBaseUrl/verify-payment';
  static const currentBid ='$apiBaseUrl/current-bid';
  static const buyNow ='$apiBaseUrl/buy-now';
  static const userBids ='$apiBaseUrl/user-bids';
  static const faq ='$apiBaseUrl/faq';
  static const aboutUs ='$apiBaseUrl/about-us';
  static const termsCondition ='$apiBaseUrl/terms-and-condition';
  static const purchaseHistory ='$apiBaseUrl/purchase-history';
  static const category ='$apiBaseUrl/category';
  static const addUserProduct ='$apiBaseUrl/add-user-product';
  static const favouriteProducts = '$apiBaseUrl/favourite-products';
  static const purchaseBuyNow = '$apiBaseUrl/purchase-buy-now';
  static const verifyOrder ='$apiBaseUrl/verify-order';
  static const addFavourite ='$apiBaseUrl/add-favourite';
  static const removeFavourite ='$apiBaseUrl/remove-favourite';
  static const buyNowCategory ='$apiBaseUrl/buyNow-category';
  static const buyNowSubCategory ='$apiBaseUrl/buyNow-subCategory';
  static const buyNowProducts ='$apiBaseUrl/buyNow-products';
  static const followList ='$apiBaseUrl/follow-list';
  static const follow ='$apiBaseUrl/follow';
  static const userAuctionIds ='$apiBaseUrl/auctionIds';
  static const filter ='$apiBaseUrl/filter';
  static const auctionFilter ='$apiBaseUrl/auction-filter';
  static const bidHistory ='$apiBaseUrl/history';
  static const updateCart ='$apiBaseUrl/update-cart';
  static const String saveFcmToken = '$apiBaseUrl/save-fcm-token';
  static const userNotifications = '$apiBaseUrl/notification';
  static const privacyPolicy ='$apiBaseUrl/privacy-and-policy';

  static const listDetail ='$apiBaseUrl/list-detail';
  static const deleteAddress ='$apiBaseUrl/delete-address';
  static const editAddress = '$apiBaseUrl/edit-address';
  static const productList = '$apiBaseUrl/product-list';
  static const followAuction ='$apiBaseUrl/follow-auction';
}