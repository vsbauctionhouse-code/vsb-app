class UserProfileModel {
  final String fullName;
  final String email;
  final String mobile;
  final String dob;
  final String? profilePhoto;
  final bool depositPaid;

  UserProfileModel({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.dob,
    this.profilePhoto,
    required this.depositPaid,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      dob: json['dob'] ?? '',
      profilePhoto: json['profilePhoto'],
      depositPaid: json['depositPaid'] ?? false,
    );
  }
}