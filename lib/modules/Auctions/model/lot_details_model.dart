class LotDetailsResponse {
  final int? code;
  final String? message;
  final LotDetails? data;

  LotDetailsResponse({this.code, this.message, this.data});

  factory LotDetailsResponse.fromJson(Map<String, dynamic> json) {
    return LotDetailsResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? LotDetails.fromJson(json['data'])
          : null,
    );
  }
}

class LotDetails {
  final String? id;
  final String lotName;
  final String? lotDescription;
  final List<String>? productIds;
  final int? estimatePrice;
  final int? reservePrice;
  final int? stepBid;
  final String? status;
  final bool? isActive;
  final bool isFollow;

  LotDetails({
    this.id,
    required this.lotName,
    this.lotDescription,
    this.productIds,
    this.estimatePrice,
    this.reservePrice,
    this.status,
    this.stepBid,
    this.isActive,
    required this.isFollow,
  });

  factory LotDetails.fromJson(Map<String, dynamic> json) {
    return LotDetails(
      id: json['_id'],
      lotName: json['lotName'],
      lotDescription: json['lotDescription'],
      productIds: (json['productIds'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      estimatePrice: json['estimatePrice'],
      reservePrice: json['reservePrice'],
      status: json['status'],
      stepBid: json['stepBid'],
      isActive: json['isActive'],
      isFollow: json['isFollow'] ?? false,
    );
  }
}