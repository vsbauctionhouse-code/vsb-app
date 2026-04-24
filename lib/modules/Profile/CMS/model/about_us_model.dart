class AboutResponse {
  final int code;
  final String message;
  final AboutData? data;

  AboutResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory AboutResponse.fromJson(Map<String, dynamic> json) {
    return AboutResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? AboutData.fromJson(json['data'])
          : null,
    );
  }
}

class AboutData {
  final String description;

  AboutData({
    required this.description,
  });

  factory AboutData.fromJson(Map<String, dynamic> json) {
    return AboutData(
      description: json['description'] ?? '',
    );
  }
}