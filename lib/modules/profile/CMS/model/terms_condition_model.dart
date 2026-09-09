class TermsConditionResponse {
  final int code;
  final String message;
  final TermsConditionData? data;

  TermsConditionResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory TermsConditionResponse.fromJson(Map<String, dynamic> json) {
    return TermsConditionResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? TermsConditionData.fromJson(json['data'])
          : null,
    );
  }
}

class TermsConditionData {
  final String description;

  TermsConditionData({
    required this.description,
  });

  factory TermsConditionData.fromJson(Map<String, dynamic> json) {
    return TermsConditionData(
      description: json['description'] ?? '',
    );
  }
}