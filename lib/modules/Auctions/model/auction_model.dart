class AuctionListResponse {
  final int? code;
  final String? message;
  final List<Auction> data;

  AuctionListResponse({
    this.code,
    this.message,
    required this.data,
  });

  factory AuctionListResponse.fromJson(Map<String, dynamic> json) {
    return AuctionListResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? List<Auction>.from(
        json['data'].map((x) => Auction.fromJson(x)),
      )
          : [],
    );
  }
}

class Auction {
  final String id;
  final String title;
  final String auctionImage;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? streamURL;
  final bool isFavourite;

  Auction({
    required this.id,
    required this.title,
    required this.auctionImage,
    this.startDate,
    this.endDate,
    this.streamURL,
    required this.isFavourite,
  });

  factory Auction.fromJson(Map<String, dynamic> json) {
    return Auction(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      auctionImage: json['auctionImage'] ?? '',
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : null,
      streamURL: json['streamURL'],
      isFavourite: json['isFollow'] ?? false,
    );
  }
}