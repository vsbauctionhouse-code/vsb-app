import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/services/razorpay_service.dart';
import '../../../core/widgets/payment_success_dialog.dart';
import '../../Bag/model/purchase_buy_now_model.dart';
import '../model/buy_now_model.dart';

class BuyNowProvider extends ChangeNotifier {
  final RazorpayService _razorpayService = RazorpayService();
  bool _isPurchasing = false;
  bool get isPurchasing => _isPurchasing;

  void setPurchasing(bool value) {
    _isPurchasing = value;
    notifyListeners();
  }

  //todo: BuyNow List
  final TextEditingController searchController = TextEditingController();

  List<BuyNowItem> homeBuyNowList = [];
  List<BuyNowItem> buyNowList = [];

  bool _homeBuyNowLoading = false;
  bool get homeBuyNowLoading => _homeBuyNowLoading;

  bool _buyNowListLoading = false;
  bool get buyNowListLoading => _buyNowListLoading;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  int currentPage = 1;
  int totalPage = 1;

  bool get canLoadMore {
    return currentPage < totalPage;
  }

  Future<void> fetchBuyNowList({
    bool isHome = false,
    bool isPagination = false,
    bool fromInit = false,
    int itemsPerPage = 10,
  }) async {
    if (isHome) {
      if (_homeBuyNowLoading) return;
      _homeBuyNowLoading = true;
      notifyListeners();
    }

    if (!isHome && isPagination) {
      if (_buyNowListLoading || !canLoadMore) return;
    }

    final previousPage = currentPage;

    if (!isHome && !isPagination) {
      currentPage = 1;
      totalPage = 1;
      buyNowList.clear();
    } else if (!isHome && isPagination) {
      currentPage++;
    }

    if (!isHome && isPagination) {
      _buyNowListLoading = true;
      notifyListeners();
    }

    if (fromInit) {
      _isLoading = true;
      notifyListeners();
    }

    _errorMessage = null;

    try {
      final search = isHome ? '' : searchController.text.trim();

      final queryParams = <String, String>{
        'page': isHome ? '1' : currentPage.toString(),
        'limit': isHome ? '5' : itemsPerPage.toString(),
        'pageSize': isHome ? '5' : itemsPerPage.toString(),
      };

      if (search.isNotEmpty) {
        queryParams['searchData'] = search;
      }

      final url = Uri.parse(ApiConstants.buyNow)
          .replace(queryParameters: queryParams)
          .toString();

      final jsonData = await ApiClient().get(url);

      if (jsonData == null) {
        currentPage = previousPage;
        _errorMessage = 'No Buy Now items available.';
        return;
      }

      final parsedResponse = BuyNowResponse.fromJson(jsonData);

      if (parsedResponse.code != 200) {
        currentPage = previousPage;
        _errorMessage = parsedResponse.message.isNotEmpty
            ? parsedResponse.message
            : 'Failed to fetch Buy Now list.';
        return;
      }

      final buyNowData = parsedResponse.data;

      if (buyNowData == null || buyNowData.data.isEmpty) {
        currentPage = previousPage;
        if (isHome) {
          homeBuyNowList.clear();
        } else if (!isPagination) {
          buyNowList.clear();
        }
        if (buyNowList.isEmpty) {
          _errorMessage = 'No Buy Now items available.';
        }
        return;
      }

      if (isHome) {
        homeBuyNowList = buyNowData.data.take(5).toList();
      } else {
        totalPage = buyNowData.totalPages;
        if (isPagination) {
          buyNowList.addAll(buyNowData.data);
        } else {
          buyNowList = List<BuyNowItem>.from(buyNowData.data);
        }
      }

      _errorMessage = null;
    } catch (e) {
      currentPage = previousPage;
      _errorMessage = 'Something went wrong. Please try again.';
    } finally {
      _homeBuyNowLoading = false;
      _buyNowListLoading = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshBuyNowList() async {
    currentPage = 1;
    totalPage = 1;
    buyNowList.clear();

    await fetchBuyNowList(
      isHome: false,
      isPagination: false,
      fromInit: true,
      itemsPerPage: 10,
    );
  }


  Future<void> fetchHomeBuyNow() async {
    await fetchBuyNowList(
      isHome: true,
      isPagination: false,
      fromInit: false,
      itemsPerPage: 5,
    );
  }



  Future<void> loadMoreBuyNow() async {
    await fetchBuyNowList(
      isHome: false,
      isPagination: true,
      fromInit: false,
      itemsPerPage: 10,
    );
  }


  Future<void> searchBuyNow() async {
    await refreshBuyNowList();
  }


  void clearSearch() {
    searchController.clear();
    notifyListeners();
  }


  @override
  void dispose() {
    searchController.dispose();
    _razorpayService.dispose();
    super.dispose();
  }


  Future<void> purchaseBuyNow({
    required BuildContext context,
    required List<String> productIds,
    required String addressId,
  }) async {
    setPurchasing(true);

    final body = {
      "productId": productIds,
      "addressId": addressId,
      "deliveryType": "delivery"
    };

    try {
      final json = await ApiClient().post(
        ApiConstants.purchaseBuyNow,
        body,
      );

      if (json != null && json["code"] == 200) {
        final model = PurchaseBuyNowModelDart.fromJson(json);

        if (model.data != null) {
         // _initAndStartRazorpay(model.data!);
          _initAndStartRazorpay(context, model.data!);
        } else {
          setPurchasing(false);
          ToastUtil.showToast('Invalid order details received');
        }
      } else {
        setPurchasing(false);
        ToastUtil.showErrorToast(json?["message"] ?? "Failed to create order");
      }
    } catch (e) {
      setPurchasing(false);
      ToastUtil.showErrorToast("Something went wrong");
    }
  }


  void _initAndStartRazorpay(
      BuildContext context,
      Data data,
      ) {
    _razorpayService.init(
      onSuccess: () async {
        setPurchasing(false);

        if (!context.mounted) return;

        await PaymentSuccessDialog.show(
          context,
          title: 'Purchase Successful!',
          message:
          'Your payment was successful. '
              'Thank you for shopping with VSB Galleria!',
          buttonText: 'Done',
          onDone: () {
            NavigationService.pushAndRemoveUntil(
              DashboardTabScreen(),
            );
          },
        );
      },
      onFailure: () {
        setPurchasing(false);

        ToastUtil.showErrorToast(
          'Payment failed or cancelled',
        );
      },
    );

    _razorpayService.openCheckout(
      key: data.key,
      orderId: data.orderId,
      amountInPaise: data.amount.toInt(),
      name: 'VSB Galleria',
      contact: data.mobileNo?.toString() ?? '',
      email: data.email,
    );
  }


// void _initAndStartRazorpay(Data data) {
  //   _razorpayService.init(
  //     onSuccess: () async {
  //       setPurchasing(false);
  //
  //       ToastUtil.showToast('Purchase Successful!');
  //       NavigationService.pushAndRemoveUntil(DashboardTabScreen());
  //     },
  //     onFailure: () {
  //       setPurchasing(false);
  //       ToastUtil.showErrorToast('Payment failed or cancelled');
  //     },
  //   );
  //
  //   _razorpayService.openCheckout(
  //     key: data.key,
  //     orderId: data.orderId,
  //     amountInPaise: data.amount.toInt(),
  //     name: "VSB Galleria",
  //     contact: data.mobileNo?.toString() ?? '',
  //     email: data.email,
  //   );
  // }

}
