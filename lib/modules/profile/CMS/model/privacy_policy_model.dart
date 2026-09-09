class PrivacyPolicyResponse {
  final int? code;
  final String? message;
  final String? data;

  PrivacyPolicyResponse({
    this.code,
    this.message,
    this.data,
  });

  factory PrivacyPolicyResponse.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'],
    );
  }
}