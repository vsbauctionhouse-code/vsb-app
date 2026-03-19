class BidHistoryResponse {
  final int code;
  final String message;
  final List<BidHistory> data;

  BidHistoryResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BidHistoryResponse.fromJson(Map<String, dynamic> json) {
    return BidHistoryResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => BidHistory.fromJson(e))
          .toList(),
    );
  }
}

class BidHistory {
  final int bidAmount;
  final String addedDate;
  final String userName;
  final String userId;

  BidHistory({
    required this.bidAmount,
    required this.addedDate,
    required this.userName,
    required this.userId,
  });

  factory BidHistory.fromJson(Map<String, dynamic> json) {
    return BidHistory(
      bidAmount: json['bidAmount'] ?? 0,
      addedDate: json['addedDate'] ?? '',
      userName: json['userName'] ?? '',
      userId: json['userId'] ?? '',
    );
  }
}