import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  final Razorpay _razorpay = Razorpay();

  VoidCallback? _onSuccess;
  VoidCallback? _onFailure;

  void init({
    VoidCallback? onSuccess,
    VoidCallback? onFailure,
  }) {
    _onSuccess = onSuccess;
    _onFailure = onFailure;

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  void openCheckout({
    required String key,
    required String orderId,
    required int amountInPaise,
    required String name,
    required String contact,
    required String email,
    Map<String, dynamic>? notes,
  }) {
    _razorpay.open({
      "key": key,
      "order_id": orderId,
      "amount": amountInPaise,
      "name": name,
      "theme": {
        "color": "#FFDDD7"
      },
      "prefill": {
        "contact": contact,
        "email": email,
      },
      "notes": notes ?? {},
    });
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) {
    debugPrint("PAYMENT SUCCESS: ${response.paymentId}");
    _onSuccess?.call();
  }

  void _onPaymentError(PaymentFailureResponse response) {
    debugPrint("PAYMENT FAILED: ${response.message}");
    _onFailure?.call();
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    debugPrint("EXTERNAL WALLET: ${response.walletName}");
  }

  void dispose() {
    _razorpay.clear();
  }
}
