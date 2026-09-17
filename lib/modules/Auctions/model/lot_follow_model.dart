class FollowLotModel {
  final int code;
  final String message;
  final List<FollowLot> data;

  FollowLotModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FollowLotModel.fromJson(Map<String, dynamic> json) {
    return FollowLotModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => FollowLot.fromJson(e))
          .toList(),
    );
  }
}

class FollowLot {
  final String id;
  final String lotName;
  final String lotImage;
  final int estimatePrice;
  final int currentBid;
  final String reservePrice;

  FollowLot({
    required this.id,
    required this.lotName,
    required this.lotImage,
    required this.estimatePrice,
    required this.currentBid,
    required this.reservePrice,
  });

  factory FollowLot.fromJson(Map<String, dynamic> json) {
    return FollowLot(
      id: json['_id'] ?? '',
      lotName: json['lotName'] ?? '',
      lotImage: json['lotImage'] ?? '',
      estimatePrice: json['estimatePrice'] ?? 0,
      currentBid: json['currentBid'] ?? 0,
      reservePrice: json['reservePrice']?.toString() ?? '', // ✅ FIXED
    );
  }
}