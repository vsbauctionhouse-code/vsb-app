// class BuyNowProductsModel {
//   final int code;
//   final String message;
//   final List<BuyNowProduct> data;
//
//   BuyNowProductsModel({
//     required this.code,
//     required this.message,
//     required this.data,
//   });
//
//   factory BuyNowProductsModel.fromJson(Map<String, dynamic> json) {
//     return BuyNowProductsModel(
//       code: json['code'] ?? 0,
//       message: json['message'] ?? '',
//       data: (json['data'] as List? ?? [])
//           .map((e) => BuyNowProduct.fromJson(e))
//           .toList(),
//     );
//   }
// }
//
// class BuyNowProduct {
//   final String productId;
//   final String productName;
//   final List<String> photos;
//   final int sellPrice;
//   final bool isActive;
//
//   BuyNowProduct({
//     required this.productId,
//     required this.productName,
//     required this.photos,
//     required this.sellPrice,
//     required this.isActive,
//   });
//
//   factory BuyNowProduct.fromJson(Map<String, dynamic> json) {
//     return BuyNowProduct(
//       productId: json['productId'] ?? '',
//       productName: json['productName'] ?? '',
//       photos:
//       (json['photos'] as List? ?? []).map((e) => e.toString()).toList(),
//       sellPrice: json['sellPrice'] ?? 0,
//       isActive: json['isActive'] ?? false,
//     );
//   }
// }



import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  ProductModel({
     this.code = 0,
     this.message = "",
     this.data,
  });

  final num code;
  final String message;
  final ProductData? data;

  ProductModel copyWith({
    num? code,
    String? message,
    ProductData? data,
  }) {
    return ProductModel(
      code: code ?? this.code,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json){
    return ProductModel(
      code: json["code"] ?? 0,
      message: json["message"] ?? "",
      data: json["data"] == null ? null : ProductData.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "code": code,
    "message": message,
    "data": data?.toJson(),
  };

  @override
  String toString(){
    return "$code, $message, $data, ";
  }

  @override
  List<Object?> get props => [
    code, message, data, ];

}

class ProductData extends Equatable {
  ProductData({
     this.auction = const [],
     this.buyNow = const [],
     this.others = const [],
  });

  final List<Auction> auction;
  final List<Auction> buyNow;
  final List<Auction> others;

  ProductData copyWith({
    List<Auction>? auction,
    List<Auction>? buyNow,
    List<Auction>? others,
  }) {
    return ProductData(
      auction: auction ?? this.auction,
      buyNow: buyNow ?? this.buyNow,
      others: others ?? this.others,
    );
  }

  factory ProductData.fromJson(Map<String, dynamic> json){
    return ProductData(
      auction: json["auction"] == null ? [] : List<Auction>.from(json["auction"]!.map((x) => Auction.fromJson(x))),
      buyNow: json["buyNow"] == null ? [] : List<Auction>.from(json["buyNow"]!.map((x) => Auction.fromJson(x))),
      others: json["others"] == null ? [] : List<Auction>.from(json["others"]!.map((x) => Auction.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
    "auction": auction.map((x) => x?.toJson()).toList(),
    "buyNow": buyNow.map((x) => x?.toJson()).toList(),
    "others": others.map((x) => x?.toJson()).toList(),
  };

  @override
  String toString(){
    return "$auction, $buyNow, $others, ";
  }

  @override
  List<Object?> get props => [
    auction, buyNow, others, ];

}

class Auction extends Equatable {
  Auction({
    required this.id,
    required this.productName,
    required this.categoryId,
    required this.subCategoryId,
    required this.sellerId,
    required this.productPhotos,
    required this.productDescription,
    required this.reservePrice,
    required this.estimatePrice,
    required this.sellPrice,
    required this.stepBid,
    required this.status,
    required this.isActive,
    required this.addedBy,
    required this.addedDate,
    required this.modifiedDate,
    required this.v,
    required this.auctionId,
    required this.startDate,
    required this.endDate,
  });

  final String id;
  final String productName;
  final String categoryId;
  final dynamic subCategoryId;
  final String sellerId;
  final List<String> productPhotos;
  final String productDescription;
  final num reservePrice;
  final num estimatePrice;
  final num sellPrice;
  final int stepBid;
  final String status;
  final bool isActive;
  final String addedBy;
  final DateTime? addedDate;
  final DateTime? modifiedDate;
  final num v;
  final String auctionId;
  final DateTime? startDate;
  final DateTime? endDate;

  Auction copyWith({
    String? id,
    String? productName,
    String? categoryId,
    dynamic? subCategoryId,
    String? sellerId,
    List<String>? productPhotos,
    String? productDescription,
    num? reservePrice,
    num? estimatePrice,
    num? sellPrice,
    int? stepBid,
    String? status,
    bool? isActive,
    String? addedBy,
    DateTime? addedDate,
    DateTime? modifiedDate,
    num? v,
    String? auctionId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Auction(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      categoryId: categoryId ?? this.categoryId,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      sellerId: sellerId ?? this.sellerId,
      productPhotos: productPhotos ?? this.productPhotos,
      productDescription: productDescription ?? this.productDescription,
      reservePrice: reservePrice ?? this.reservePrice,
      estimatePrice: estimatePrice ?? this.estimatePrice,
      sellPrice: sellPrice ?? this.sellPrice,
      stepBid: stepBid ?? this.stepBid,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      addedBy: addedBy ?? this.addedBy,
      addedDate: addedDate ?? this.addedDate,
      modifiedDate: modifiedDate ?? this.modifiedDate,
      v: v ?? this.v,
      auctionId: auctionId ?? this.auctionId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  factory Auction.fromJson(Map<String, dynamic> json){
    return Auction(
      id: json["_id"] ?? "",
      productName: json["productName"] ?? "",
      categoryId: json["categoryId"] ?? "",
      subCategoryId: json["subCategoryId"],
      sellerId: json["sellerId"] ?? "",
      productPhotos: json["productPhotos"] == null ? [] : List<String>.from(json["productPhotos"]!.map((x) => x)),
      productDescription: json["productDescription"] ?? "",
      reservePrice: json["reservePrice"] ?? 0,
      estimatePrice: json["estimatePrice"] ?? 0,
      sellPrice: json["sellPrice"] ?? 0,
      stepBid: json["stepBid"] ?? 0,
      status: json["status"] ?? "",
      isActive: json["isActive"] ?? false,
      addedBy: json["addedBy"] ?? "",
      addedDate: DateTime.tryParse(json["addedDate"] ?? ""),
      modifiedDate: DateTime.tryParse(json["modifiedDate"] ?? ""),
      v: json["__v"] ?? 0,
      auctionId: json["auctionId"] ?? "",
      startDate: DateTime.tryParse(json["startDate"] ?? ""),
      endDate: DateTime.tryParse(json["endDate"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "productName": productName,
    "categoryId": categoryId,
    "subCategoryId": subCategoryId,
    "sellerId": sellerId,
    "productPhotos": productPhotos.map((x) => x).toList(),
    "productDescription": productDescription,
    "reservePrice": reservePrice,
    "estimatePrice": estimatePrice,
    "sellPrice": sellPrice,
    "stepBid": stepBid,
    "status": status,
    "isActive": isActive,
    "addedBy": addedBy,
    "addedDate": addedDate?.toIso8601String(),
    "modifiedDate": modifiedDate?.toIso8601String(),
    "__v": v,
    "auctionId": auctionId,
    "startDate": startDate?.toIso8601String(),
    "endDate": endDate?.toIso8601String(),
  };

  @override
  String toString(){
    return "$id, $productName, $categoryId, $subCategoryId, $sellerId, $productPhotos, $productDescription, $reservePrice, $estimatePrice, $sellPrice, $stepBid, $status, $isActive, $addedBy, $addedDate, $modifiedDate, $v, $auctionId, $startDate, $endDate, ";
  }

  @override
  List<Object?> get props => [
    id, productName, categoryId, subCategoryId, sellerId, productPhotos, productDescription, reservePrice, estimatePrice, sellPrice, stepBid, status, isActive, addedBy, addedDate, modifiedDate, v, auctionId, startDate, endDate, ];

}

/*
{
	"code": 200,
	"message": "list of products",
	"data": {
		"auction": [
			{
				"_id": "69c7ccd0112aac71df80fcb8",
				"productName": "Necklace",
				"categoryId": "69c77a814d2b6b8107e9f9aa",
				"subCategoryId": null,
				"sellerId": "699d39dc72fc43bdbb0e34c4",
				"productPhotos": [
					"https://vsb.youdoyou.cloud/uploads/products/1774701776932-834881904.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701776934-825218163.jpg"
				],
				"productDescription": "<p>this is the antique product</p>",
				"reservePrice": 1000,
				"estimatePrice": 2000,
				"sellPrice": 4000,
				"stepBid": 150,
				"status": "upcoming",
				"isActive": true,
				"addedBy": "699c021fc973c816b45e3462",
				"addedDate": "2026-03-28T12:42:56.938Z",
				"modifiedDate": "2026-03-28T12:42:56.938Z",
				"__v": 0,
				"auctionId": "69ca5204cb5b0215fbd67c9e",
				"startDate": "2026-03-31T10:36:00.000Z",
				"endDate": "2026-04-08T06:30:00.000Z"
			},
			{
				"_id": "69ca146e0546e8f7064839f4",
				"productName": "Ring",
				"categoryId": "69c77a814d2b6b8107e9f9aa",
				"subCategoryId": null,
				"sellerId": "69c237f6c4a3bc505b56b252",
				"productPhotos": [
					"https://vsb.youdoyou.cloud/uploads/products/1774851182169-24322904.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774851182197-434371275.jpg"
				],
				"productDescription": "<p>this is antique product</p>",
				"reservePrice": 1000,
				"estimatePrice": 9000,
				"sellPrice": 8500,
				"stepBid": 500,
				"status": "upcoming",
				"isActive": true,
				"addedBy": "699c021fc973c816b45e3462",
				"addedDate": "2026-03-30T06:13:02.220Z",
				"modifiedDate": "2026-03-30T09:26:41.491Z",
				"__v": 0,
				"auctionId": "69ca4e95cb5b0215fbd67b78",
				"startDate": "2026-04-09T22:20:00.000Z",
				"endDate": "2026-04-28T18:30:00.000Z"
			}
		],
		"buyNow": [
			{
				"_id": "69c7cb8d878e335e9ab28319",
				"productName": "Broochs",
				"categoryId": "69c779be4d2b6b8107e9f99b",
				"subCategoryId": null,
				"sellerId": "69c237f6c4a3bc505b56b252",
				"productPhotos": [
					"https://vsb.youdoyou.cloud/uploads/products/1774701453409-987964717.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701453412-600136463.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701453413-358348279.jpg"
				],
				"productDescription": "<p>this is the antique product</p>",
				"reservePrice": 657,
				"estimatePrice": 657,
				"sellPrice": 8756,
				"stepBid": 45,
				"status": "ACTIVE",
				"isActive": true,
				"addedBy": "699c021fc973c816b45e3462",
				"addedDate": "2026-03-28T12:37:33.430Z",
				"modifiedDate": "2026-03-30T09:28:24.398Z",
				"__v": 0
			},
			{
				"_id": "69c7cc34878e335e9ab2833d",
				"productName": "Earrings",
				"categoryId": "69c779be4d2b6b8107e9f99b",
				"subCategoryId": null,
				"sellerId": "69c237f6c4a3bc505b56b252",
				"productPhotos": [
					"https://vsb.youdoyou.cloud/uploads/products/1774701620884-245982127.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701620894-829380579.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701620919-20879976.jpg"
				],
				"productDescription": "<p>this is the antique product</p>",
				"reservePrice": 5000,
				"estimatePrice": 8000,
				"sellPrice": 6000,
				"stepBid": 500,
				"status": "ACTIVE",
				"isActive": true,
				"addedBy": "699c021fc973c816b45e3462",
				"addedDate": "2026-03-28T12:40:20.926Z",
				"modifiedDate": "2026-03-30T09:08:27.841Z",
				"__v": 0
			}
		],
		"others": [
			{
				"_id": "69c7ca50878e335e9ab282ed",
				"productName": "Bangles & Bracelet",
				"categoryId": "69c779be4d2b6b8107e9f99b",
				"subCategoryId": null,
				"sellerId": "699d39dc72fc43bdbb0e34c4",
				"productPhotos": [
					"https://vsb.youdoyou.cloud/uploads/products/1774701136869-712049734.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701136873-909506646.jpg",
					"https://vsb.youdoyou.cloud/uploads/products/1774701136874-976982670.jpg"
				],
				"productDescription": "<p>this is the antique product&nbsp;</p>",
				"reservePrice": 10000,
				"estimatePrice": 15000,
				"sellPrice": 20000,
				"stepBid": 200,
				"status": "ACTIVE",
				"isActive": true,
				"addedBy": "699c021fc973c816b45e3462",
				"addedDate": "2026-03-28T12:32:16.882Z",
				"modifiedDate": "2026-03-28T12:32:16.883Z",
				"__v": 0
			}
		]
	}
}*/