import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../../../profile/profile_section/provider/profile_provider.dart';
import '../model/deposit_model.dart';
import '../model/order_model.dart';

class DepositProvider extends ChangeNotifier {
  DepositDetailsModel? depositDetails;
  bool isLoading = false;
  String? errorMessage;

  bool isPaymentLoading = false;
  String? paymentError;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // ---------------- FETCH DEPOSIT DETAILS ----------------
  Future<void> fetchDepositDetails(BuildContext context) async {
    _setLoading(true);
    errorMessage = null;

    try {
      final res = await ApiClient().get(ApiConstants.depositDetails);
      // final res = await callGetApi(ApiConstants.depositDetails);

      if (res != null && res['code'] == 200) {
        final data = res['data'];
        if (data != null) {
          depositDetails = DepositDetailsModel.fromJson(data);
        }
      } else {
        errorMessage = res?['message'] ?? "Failed to fetch deposit details";
        showSnackBar(errorMessage!, context,isError: true);
      }
    } catch (e) {
      errorMessage = e.toString();
      showSnackBar(errorMessage!, context);
    }

    _setLoading(false);
  }

  int get depositAmount => depositDetails?.depositAmount ?? 0;

  void clearDeposit() {
    depositDetails = null;
    notifyListeners();
  }

  Future<String?> createOrder(BuildContext context, int amount) async {
    try {
      final res = await ApiClient().post(
        ApiConstants.orderDeposit,
        {
          "amount": amount.toString(),
          "paymentType": "DEPOSIT",
        },
      );

      if (res['code'] == 201) {
        final orderData = res['data']['order'];
        final order = CreateOrderModel.fromJson(orderData);
        return order.orderId;
      } else {
        paymentError = res['message'] ?? "Failed to create order";
        if (context.mounted) {
          showSnackBar(paymentError!, context);
        }
        return null;
      }
    } catch (e) {
      paymentError = "Something went wrong";
      if (context.mounted) {
        showSnackBar(paymentError!, context);
      }
      return null;
    }
  }
  // Future<String?> createOrder(BuildContext context, int amount) async {
  //   String? createdOrderId;
  //
  //   await callPostApi(
  //     ApiConstants.orderDeposit,
  //     context,
  //     {
  //       "amount": amount.toString(),
  //       "paymentType": "DEPOSIT",
  //     },
  //     onSuccess: (res) {
  //       if (res['code'] == 201) {
  //         final orderData = res['data']['order'];
  //         final order = CreateOrderModel.fromJson(orderData);
  //         createdOrderId = order.orderId;
  //       } else {
  //         paymentError = res['message'] ?? "Failed to create order";
  //         showSnackBar(paymentError!, context);
  //       }
  //     },
  //   );
  //
  //   return createdOrderId;
  // }

  Future<bool> verifyPayment(
      BuildContext context,
      String orderId,
      ) async {
    try {
      final res = await ApiClient().post(
        ApiConstants.verifyDeposit,
        {
          "orderId": orderId,
          "paymentId": "1234567890",
          "signature": "dsdsdasda",
        },
      );

      if (res['code'] == 200) {
        return true;
      } else {
        if (context.mounted) {
          showSnackBar(
            res['message'] ?? "Verification failed",
            context,
          );
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        showSnackBar("Something went wrong", context);
      }
      return false;
    }
  }
  // Future<bool> verifyPayment(
  //     BuildContext context,
  //     String orderId,
  //     ) async
  // {
  //   bool isSuccess = false;
  //
  //   final res = await ApiClient().post(
  //   await callPostApi(
  //     ApiConstants.verifyDeposit,
  //     context,
  //     {
  //       "orderId": orderId,
  //       "paymentId": "1234567890",
  //       "signature": "dsdsdasda",
  //     },
  //     onSuccess: (res) {
  //       if (res['code'] == 200) {
  //         isSuccess = true;
  //       } else {
  //         showSnackBar(res['message'] ?? "Verification failed", context,);
  //       }
  //     },
  //   );
  //
  //   return isSuccess;
  // }

  Future<void> payDeposit(BuildContext context, int amount) async {
    isPaymentLoading = true;
    notifyListeners();

    try {
      final orderId = await createOrder(context, amount);

      if (orderId != null) {
        final verified = await verifyPayment(context, orderId);

        if (verified) {
          // showSnackBar("Deposit Successful", context,isSuccess: true);

          // Refresh profile to update depositPaid flag
          await context.read<ProfileProvider>().fetchProfile(context);
        }
      }
    } catch (e) {
      showSnackBar("Something went wrong", context);
    }

    isPaymentLoading = false;
    notifyListeners();
  }
}