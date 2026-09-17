// enum BidType {
//   product,
//   lot,
//   unknown,
// }
//
// class UserBidResponse {
//   final int code;
//   final String message;
//   final List<UserBid> data;
//
//   UserBidResponse({
//     required this.code,
//     required this.message,
//     required this.data,
//   });
//
//
//   factory UserBidResponse.fromJson(Map<String, dynamic> json) {
//     return UserBidResponse(
//       code: json['code'] ?? 0,
//       message: json['message'] ?? '',
//       data: json['data'] != null
//           ? List<UserBid>.from(
//           json['data'].map((x) => UserBid.fromJson(x)))
//           : [],
//     );
//   }
// }
//
// class UserBid {
//   final BidType type;
//   final String? lotId;
//   final String? productId;
//   final String name;
//   final dynamic photos;
//   final int yourBid;
//   final int highestBid;
//   final String status;
//
//   UserBid({
//     required this.type,
//     this.lotId,
//     this.productId,
//     required this.name,
//     required this.photos,
//     required this.yourBid,
//     required this.highestBid,
//     required this.status,
//   });
//
//   factory UserBid.fromJson(Map<String, dynamic> json) {
//     return UserBid(
//       type: _mapType(json['type']),
//       lotId: json['lotId'],
//       productId: json['productId'],
//       name: json['name'] ?? '',
//       photos: json['photos'],
//       yourBid: json['yourBid'] ?? 0,
//       highestBid: json['highestBid'] ?? 0,
//       status: json['status'] ?? '',
//     );
//   }
//
//   static BidType _mapType(String? type) {
//     switch (type?.toUpperCase()) {
//       case "PRODUCT":
//         return BidType.product;
//       case "LOT":
//         return BidType.lot;
//       default:
//         return BidType.unknown;
//     }
//   }
//
//   bool get isProduct => type == BidType.product;
//   bool get isLot => type == BidType.lot;
//
//   String get id {
//     if (isLot) return lotId ?? "";
//     if (isProduct) return productId ?? "";
//     return "";
//   }
//
//   String get image {
//     if (photos == null) return '';
//
//     if (photos is String) return photos;
//
//     if (photos is List && photos.isNotEmpty) {
//       return photos.first;
//     }
//
//     return '';
//   }
// }

enum BidType {
  product,
  lot,
  unknown,
}

class UserBidsResponse {
  final int code;
  final String message;
  final UserBidsData? data;

  UserBidsResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory UserBidsResponse.fromJson(Map<String, dynamic> json) {
    return UserBidsResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? UserBidsData.fromJson(json['data'])
          : null,
    );
  }
}

class UserBidsData {
  final List<UserBid> data;
  final AuctionDate? auctionDate;

  UserBidsData({
    required this.data,
    this.auctionDate,
  });

  factory UserBidsData.fromJson(Map<String, dynamic> json) {
    return UserBidsData(
      data: json['data'] != null
          ? List<UserBid>.from(
        json['data'].map(
              (x) => UserBid.fromJson(x),
        ),
      )
          : [],
      auctionDate: json['auctionDate'] != null
          ? AuctionDate.fromJson(json['auctionDate'])
          : null,
    );
  }
}

class UserBid {
  final BidType type;
  final String? lotId;
  final String? productId;
  final String name;
  final List<String> photos;
  final num yourBid;
  final num highestBid;
  final String status;

  UserBid({
    required this.type,
    this.lotId,
    this.productId,
    required this.name,
    required this.photos,
    required this.yourBid,
    required this.highestBid,
    required this.status,
  });


  factory UserBid.fromJson(Map<String, dynamic> json) {
    return UserBid(
      type: _mapType(json['type']),
      lotId: json['lotId'],
      productId: json['productId'],
      name: json['name'] ?? '',
      photos: json['photos'] != null
          ? List<String>.from(json['photos'])
          : [],
      yourBid: json['yourBid'] ?? 0,
      highestBid: json['highestBid'] ?? 0,
      status: json['status'] ?? '',
    );
  }

  static BidType _mapType(String? type) {
    switch (type?.toUpperCase()) {
      case 'PRODUCT':
        return BidType.product;
      case 'LOT':
        return BidType.lot;
      default:
        return BidType.unknown;
    }
  }

  bool get isProduct => type == BidType.product;

  bool get isLot => type == BidType.lot;

  String get id {
    if (isLot) {
      return lotId ?? '';
    }

    if (isProduct) {
      return productId ?? '';
    }

    return '';
  }

  String get image {
    return photos.isNotEmpty ? photos.first : '';
  }
}

class AuctionDate {
  final DateTime? startDate;
  final DateTime? endDate;

  AuctionDate({
    this.startDate,
    this.endDate,
  });

  factory AuctionDate.fromJson(Map<String, dynamic> json) {
    return AuctionDate(
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : null,
    );
  }
}