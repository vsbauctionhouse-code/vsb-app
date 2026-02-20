class ApiConstants {
  // static const String baseUrl = 'https://society-backend-ei43.onrender.com';
  static const String baseUrl = 'http://192.168.1.13:5000';
  static const String imageUrl = '$baseUrl/uploads/';
  static const String apiBaseUrl = '$baseUrl/api/user';

  //! Authentication
  static const login = '$apiBaseUrl/login';
  static const signup = '$apiBaseUrl/signup';
  static const otpVerify = '$apiBaseUrl/verify-otp';

}