import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../model/address_model.dart';

class AddressProvider extends ChangeNotifier {

  AddressResponse _userAddressResponse = AddressResponse(
    code: 0,
    message: '',
    data: AddressData(
      billingAddress: null,
      addresses: [],
    ),
  ); //! User Address List

  AddressResponse get userAddressResponse => _userAddressResponse;

  Address? _selectedAddress;
  Address? get selectedAddress => _selectedAddress;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void selectAddress(Address address) {
    _selectedAddress = address;
    notifyListeners();
  }

  Future<void> fetchUserAddresses() async {
    _isLoading = true;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(ApiConstants.userAddress);

      if (jsonData != null) {
        _userAddressResponse = AddressResponse.fromJson(jsonData);

        _selectedAddress ??= _userAddressResponse.data?.billingAddress ??
                  (_userAddressResponse.data?.addresses?.isNotEmpty == true
                      ? _userAddressResponse.data!.addresses!.first
                      : null);
      }
    } catch (e) {
      debugPrint('fetchUserAddresses Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // AddressResponse _userAddressResponse = AddressResponse(code: 0, message: '', data: []); //! User Address List
  //
  // AddressResponse get userAddressResponse => _userAddressResponse;
  //
  // Address? _selectedAddress; //! Selected Address
  // Address? get selectedAddress => _selectedAddress;
  //
  // bool _isLoading = false;
  // bool get isLoading => _isLoading;
  //
  // void selectAddress(Address address) {
  //   _selectedAddress = address;
  //   notifyListeners();
  // }
  //
  // Future<void> fetchUserAddresses() async {
  //   _isLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final jsonData = await ApiClient().get(ApiConstants.userAddress);
  //
  //     if (jsonData != null) {
  //       _userAddressResponse = AddressResponse.fromJson(jsonData);
  //
  //       if (_selectedAddress == null &&
  //           _userAddressResponse.data != null &&
  //           _userAddressResponse.data!.isNotEmpty) {
  //         _selectedAddress = _userAddressResponse.data!.first;
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('fetchUserAddresses Error: $e');
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }

  // Future<void> fetchUserAddresses() async {
  //   final jsonData = await ApiClient().get(ApiConstants.userAddress);
  //   // final jsonData = await callGetApi(ApiConstants.userAddress);
  //
  //   if (jsonData != null) {
  //     _userAddressResponse = AddressResponse.fromJson(jsonData);
  //
  //     if (_selectedAddress == null &&  // Auto-select first address if nothing selected
  //         _userAddressResponse.data != null &&
  //         _userAddressResponse.data!.isNotEmpty) {
  //       _selectedAddress = _userAddressResponse.data!.first;
  //     }
  //
  //     notifyListeners();
  //   }
  // }

  bool _isAddingAddress = false;
  bool get isAddingAddress => _isAddingAddress;

  Future<void> addUserAddress({
    required BuildContext context,
    required Map<String, String> body,
  }) async {
    _isAddingAddress = true;
    notifyListeners();

    try {
      final jsonData = await ApiClient().post(
        ApiConstants.addAddress,
        body,
      );

      if (jsonData['code'] == 200 || jsonData['code'] == 201) {
        if (context.mounted) {
          ToastUtil.showToast('Address added successfully');
        }

        await fetchUserAddresses();

        if (context.mounted) {
          NavigationService.pop();
        }
      } else {
        if (context.mounted) {
          ToastUtil.showToast(jsonData['message'] ?? "Failed to add address");
        }
      }
    } catch (e) {
      if (context.mounted) {
        ToastUtil.showErrorToast("Something went wrong");
      }
    } finally {
      _isAddingAddress = false;
      notifyListeners();
    }
  }

  // Future<void> addUserAddress({
  //   required BuildContext context,
  //   required Map<String, String> body,
  // }) async
  // {
  //   _isAddingAddress = true;
  //   notifyListeners();
  //
  //   await callPostApi(
  //     ApiConstants.addAddress,
  //     context,
  //     body,
  //     onSuccess: (jsonData) async {
  //       showSnackBar('Address added successfully', context);
  //
  //       await fetchUserAddresses();
  //
  //       if (context.mounted) {
  //         Navigator.pop(context);
  //       }
  //     },
  //   );
  //
  //   _isAddingAddress = false;
  //   notifyListeners();
  // }

  bool _isDeletingAddress = false;
  bool get isDeletingAddress => _isDeletingAddress;

  Future<void> deleteUserAddress({
    required BuildContext context,
    required String id,
  }) async
  {
    _isDeletingAddress = true;
    notifyListeners();

    final jsonData = await callDeleteApi(
      ApiConstants.deleteAddress,
      context,
      {"id": id},
    );

    if (jsonData != null) {
      showSnackBar('Address deleted successfully', context);

      // Reset selected if deleted
      if (_selectedAddress?.id == id) {
        _selectedAddress = null;
      }

      await fetchUserAddresses();
    }

    _isDeletingAddress = false;
    notifyListeners();
  }


  bool _isUpdatingAddress = false;
  bool get isUpdatingAddress => _isUpdatingAddress;

  Future<void> updateUserAddress({
    required BuildContext context,
    required Map<String, dynamic> body,
  }) async {
    _isUpdatingAddress = true;
    notifyListeners();

    await callPutApi(
      ApiConstants.editAddress,
      context,
      body,
      onSuccess: (jsonData) async {
        showSnackBar('Address updated successfully', context);

        // ❌ REMOVE local update (no data returned)
        // Address.fromJson(jsonData["data"]);

        // ✅ Fetch updated list from server
        await fetchUserAddresses();

        if (context.mounted) {
          Navigator.pop(context);
        }
      },
    );

    _isUpdatingAddress = false;
    notifyListeners();
  }
}

