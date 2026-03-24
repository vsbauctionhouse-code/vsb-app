class ListingDetailResponse {
  final int? code;
  final String? message;
  final ListingDetailData? data;

  ListingDetailResponse({
    this.code,
    this.message,
    this.data,
  });

  factory ListingDetailResponse.fromJson(Map<String, dynamic> json) {
    return ListingDetailResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? ListingDetailData.fromJson(json['data'])
          : null,
    );
  }
}

class ListingDetailData {
  final String? id;
  final String? transportCost;
  final String? purchaseInfo;
  final String? contactInfo;

  ListingDetailData({
    this.id,
    this.transportCost,
    this.purchaseInfo,
    this.contactInfo,
  });

  factory ListingDetailData.fromJson(Map<String, dynamic> json) {
    return ListingDetailData(
      id: json['_id'],
      transportCost: json['transportCost'],
      purchaseInfo: json['purchaseInfo'],
      contactInfo: json['contactInfo'],
    );
  }
}