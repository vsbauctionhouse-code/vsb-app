// class BuyNowResponse {
//   final int code;
//   final String message;
//   final List<BuyNowItem> data;
//   final int totalPages;
//
//   BuyNowResponse({
//     required this.code,
//     required this.message,
//     required this.data,
//     required this.totalPages,
//   });
//
//   factory BuyNowResponse.fromJson(Map<String, dynamic> json) {
//     final responseData = json['data'];
//
//     return BuyNowResponse(
//       code: json['code'] is num
//           ? (json['code'] as num).toInt()
//           : 0,
//
//       message: json['message']?.toString() ?? '',
//
//       data: responseData is Map &&
//           responseData['data'] is List
//           ? List<BuyNowItem>.from(
//         (responseData['data'] as List).map(
//               (item) => BuyNowItem.fromJson(
//             Map<String, dynamic>.from(item),
//           ),
//         ),
//       )
//           : [],
//
//       totalPages: responseData is Map &&
//           responseData['totalPages'] is num
//           ? (responseData['totalPages'] as num).toInt()
//           : 1,
//     );
//   }
// }
//
// class BuyNowItem {
//   final String id;
//   final String productName;
//   final List<String> productPhotos;
//   final int sellPrice;
//   final bool isActive;
//   final bool isFavourite;
//
//   BuyNowItem({
//     required this.id,
//     required this.productName,
//     required this.productPhotos,
//     required this.sellPrice,
//     required this.isActive,
//     required this.isFavourite,
//   });
//
//   factory BuyNowItem.fromJson(Map<String, dynamic> json) {
//     return BuyNowItem(
//       id: json['_id'] ?? "",
//       productName: json['productName'] ?? "",
//       productPhotos: json['productPhotos'] != null
//           ? List<String>.from(json['productPhotos'])
//           : [],
//       sellPrice: json['sellPrice'] ?? 0,
//       isActive: json['isActive'] ?? false,
//       isFavourite: json['isFavourite'] ?? false,
//     );
//   }
// }
//

class BuyNowResponse {
  final num code;
  final String message;
  final BuyNowData? data;

  BuyNowResponse({
    required this.code,
    required this.message,
    this.data,
  });

  factory BuyNowResponse.fromJson(dynamic json) {
    if (json is! Map) {
      return BuyNowResponse(code: 0, message: "Invalid format", data: null);
    }

    final map = Map<String, dynamic>.from(json);
    return BuyNowResponse(
      code: map["code"] ?? 0,
      message: map["message"]?.toString() ?? "",
      data: map["data"] != null ? BuyNowData.fromJson(map["data"]) : null,
    );
  }
}

class BuyNowData {
  final List<BuyNowItem> data;
  final int totalPages;

  BuyNowData({
    required this.data,
    required this.totalPages,
  });

  factory BuyNowData.fromJson(dynamic json) {
    List<BuyNowItem> items = [];
    int pages = 1;

    // Case 1: "data" is a Map -> { "data": [...], "totalPages": X }
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      pages = (map["totalPages"] as num?)?.toInt() ?? 1;

      final rawList = map["data"];
      if (rawList is List) {
        items = rawList
            .where((x) => x != null && x is Map)
            .map((x) => BuyNowItem.fromJson(Map<String, dynamic>.from(x)))
            .toList();
      }
    }
    // Case 2: "data" is directly a List -> [ {...}, {...} ]
    else if (json is List) {
      items = json
          .where((x) => x != null && x is Map)
          .map((x) => BuyNowItem.fromJson(Map<String, dynamic>.from(x)))
          .toList();
    }

    return BuyNowData(
      totalPages: pages,
      data: items,
    );
  }
}

class BuyNowItem {
  final bool isFavourite;
  final String id;
  final String productName;
  final List<String> productPhotos;
  final num sellPrice;
  final bool isActive;

  BuyNowItem({
    required this.isFavourite,
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.sellPrice,
    required this.isActive,
  });

  factory BuyNowItem.fromJson(Map<String, dynamic> json) {
    final photos = json["productPhotos"];
    List<String> parsedPhotos = [];

    if (photos is List) {
      parsedPhotos = photos.map((e) => e.toString()).toList();
    }

    return BuyNowItem(
      isFavourite: json["isFavourite"] == true,
      id: json["_id"]?.toString() ?? json["id"]?.toString() ?? "",
      productName: json["productName"]?.toString() ?? "",
      productPhotos: parsedPhotos,
      sellPrice: (json["sellPrice"] as num?) ?? 0,
      isActive: json["isActive"] == true,
    );
  }
}