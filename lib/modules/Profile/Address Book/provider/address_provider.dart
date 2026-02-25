import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../model/address model.dart';

class AddressProvider extends ChangeNotifier {
  //! User Address List
  AddressResponse _userAddressResponse =
  AddressResponse(code: 0, message: '', data: []);

  AddressResponse get userAddressResponse => _userAddressResponse;

  //! Selected Address
  Address? _selectedAddress;
  Address? get selectedAddress => _selectedAddress;

  void selectAddress(Address address) {
    _selectedAddress = address;
    notifyListeners();
  }

  Future<void> fetchUserAddresses() async {
    final jsonData = await callGetApi(ApiConstants.userAddress);

    if (jsonData != null) {
      _userAddressResponse = AddressResponse.fromJson(jsonData);

      // Auto-select first address if nothing selected
      if (_selectedAddress == null &&
          _userAddressResponse.data != null &&
          _userAddressResponse.data!.isNotEmpty) {
        _selectedAddress = _userAddressResponse.data!.first;
      }

      notifyListeners();
    }
  }

  bool _isAddingAddress = false;
  bool get isAddingAddress => _isAddingAddress;

  Future<void> addUserAddress({
    required BuildContext context,
    required Map<String, String> body,
  }) async
  {
    _isAddingAddress = true;
    notifyListeners();

    await callPostApi(
      ApiConstants.addAddress,
      context,
      body,
      onSuccess: (jsonData) async {
        showSnackBar('Address added successfully', context);

        await fetchUserAddresses();

        if (context.mounted) {
          Navigator.pop(context);
        }
      },
    );

    _isAddingAddress = false;
    notifyListeners();
  }
}

