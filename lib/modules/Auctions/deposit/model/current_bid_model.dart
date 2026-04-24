class CurrentBidResponse {
  final int code;
  final String message;
  final CurrentBidData? data;

  CurrentBidResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory CurrentBidResponse.fromJson(Map<String, dynamic> json) {
    return CurrentBidResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? "",
      data: json['data'] != null
          ? CurrentBidData.fromJson(json['data'])
          : null,
    );
  }
}

class CurrentBidData {
  final int currentBid;

  CurrentBidData({
    required this.currentBid,
  });

  factory CurrentBidData.fromJson(Map<String, dynamic> json) {
    return CurrentBidData(
      currentBid: json['currentBid'] ?? 0,
    );
  }
}