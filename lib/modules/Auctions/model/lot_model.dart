class AuctionLotsResponse {
  int? code;
  String? message;
  LotsData? data;

  AuctionLotsResponse({
    this.code,
    this.message,
    this.data,
  });

  AuctionLotsResponse.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data =
    json['data'] != null ? LotsData.fromJson(json['data']) : null;
  }
}

class LotsData {
  List<AuctionLot> lots;

  LotsData({required this.lots});

  LotsData.fromJson(Map<String, dynamic> json)
      : lots = json['Lots'] != null
      ? List<AuctionLot>.from(
    json['Lots'].map((x) => AuctionLot.fromJson(x)),
  )
      : [];
}

class AuctionLot {
  String id;
  String lotName;
  String lotImage;
  int estimatePrice;
  int currentBid;
  final String reservePrice;
  final bool isFavourite;
  final bool isFollow;

  AuctionLot({
    required this.id,
    required this.lotName,
    required this.lotImage,
    required this.estimatePrice,
    required this.currentBid,
    required this.reservePrice,
    required this.isFavourite,
    required this.isFollow
  });

  factory AuctionLot.fromJson(Map<String, dynamic> json) {
    return AuctionLot(
      id: json['_id'],
      lotName: json['lotName'],
      lotImage: json['lotImage'],
      estimatePrice: json['estimatePrice'],
      currentBid: json['currentBid'],
      reservePrice: json['reservePrice']?.toString() ?? '',
      isFavourite: json['isFavourite'] ?? false,
      isFollow: json['isFollow'] ?? false,
    );
  }
}