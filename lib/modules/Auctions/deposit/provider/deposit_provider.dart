import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/services/razorpay_service.dart';
import '../model/deposit_model.dart';
import '../model/order_model.dart';

class DepositProvider extends ChangeNotifier {
  final RazorpayService _razorpayService = RazorpayService();
  DepositDetailsModel? depositDetails;
  bool isLoading = false;
  String? errorMessage;

  bool isPaymentLoading = false;
  String? paymentError;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchDepositDetails() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final res = await ApiClient().get(ApiConstants.depositDetails);

      if (res != null && res['code'] == 200) {
        final data = res['data'];
        if (data != null) {
          depositDetails = DepositDetailsModel.fromJson(data);
        }
      } else {
        errorMessage = res?['message'] ?? "Failed to fetch deposit details";
        ToastUtil.showErrorToast(errorMessage!);
      }
    } catch (e) {
      errorMessage = e.toString();
      ToastUtil.showErrorToast(errorMessage!);
    }

    _setLoading(false);
  }

  int get depositAmount => depositDetails?.depositAmount ?? 0;

  void clearDeposit() {
    depositDetails = null;
    notifyListeners();
  }

  Future<void> createOrder(BuildContext context, int amount) async {
    isPaymentLoading = true;
    notifyListeners();

    try {
      final res = await ApiClient().post(
        ApiConstants.orderDeposit,
        {
          "amount": amount.toString(),
          "paymentType": "DEPOSIT",
        },
      );

      if (res != null && res['code'] == 201) {
        final orderModel = CreateOrderModel.fromJson(res);

        if (orderModel.data != null) {
          _initAndStartRazorpay(orderModel.data!);
        } else {
          _handleError("Invalid order data");
        }
      } else {
        _handleError(res?['message'] ?? "Failed to create order");
      }
    } catch (e) {
      _handleError("Something went wrong creating order");
    }
  }

  void _initAndStartRazorpay(OrderData data) {
    _razorpayService.init(
      onSuccess: () async {
        isPaymentLoading = false;
        notifyListeners();
        profileProvider().fetchProfile();
          NavigationService.pop();

      },
      onFailure: () {
        _handleError("Payment failed or cancelled");
      },
    );

    _razorpayService.openCheckout(
      key: data.key,
      orderId: data.paymentOrderId,
      amountInPaise: data.amount,
      name: "VSB Galleria",
      contact: data.mobileNo ?? '',
      email: data.email,
    );
  }

  void _handleError(String message) {
    isPaymentLoading = false;
    paymentError = message;
    notifyListeners();
    ToastUtil.showErrorToast(paymentError!);
  }

}