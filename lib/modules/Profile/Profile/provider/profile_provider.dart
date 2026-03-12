import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../model/profile_model.dart';

class ProfileProvider extends ChangeNotifier {

  UserProfileModel? profile;
  bool isLoading = false;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  // ---------------- FETCH PROFILE ----------------
  Future<void> fetchProfile(BuildContext context) async {
    setLoading(true);

    final res = await callGetApi(ApiConstants.userProfile);

    if (res != null) {
      if (res['code'] == 200) {
        final profileJson = res['data']?['formattedProfile'];

        if (profileJson != null) {
          profile = UserProfileModel.fromJson(profileJson);
        }
      } else {
        showSnackBar(res['message'], context);
      }
    } else {
      showSnackBar("Something went wrong", context);
    }

    setLoading(false);
    notifyListeners();
  }

  void clearProfile() {
    profile = null;
    notifyListeners();
  }

  bool isUpdating = false;

  void setUpdating(bool value) {
    isUpdating = value;
    notifyListeners();
  }

  Future<void> updateProfile({
    required BuildContext context,
    required String fullName,
    required String mobile,
    required String dob,
    File? profilePhoto,
  }) async
  {
    setUpdating(true);

    await callPatchApi(
      ApiConstants.updateProfile,
      context,
      {
        "fullName": fullName,
        "mobile": mobile,
        "dob": dob,
      },
      filesWithKeys: profilePhoto != null
          ? {"profilePhoto": profilePhoto}
          : null,
      onSuccess: (res) async {
        showSnackBar(res['message'], context,isSuccess: true);
        await fetchProfile(context);
      },
    );

    setUpdating(false);
  }

}