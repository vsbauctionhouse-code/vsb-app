import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  const ProductModel({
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
  const ProductData({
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
      auction: json["auction"] == null ? [] : List<Auction>.from(json["auction"].map((x) => Auction.fromJson(x))),
      buyNow: json["buyNow"] == null ? [] : List<Auction>.from(json["buyNow"].map((x) => Auction.fromJson(x))),
      others: json["others"] == null ? [] : List<Auction>.from(json["others"].map((x) => Auction.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
    "auction": auction.map((x) => x.toJson()).toList(),
    "buyNow": buyNow.map((x) => x.toJson()).toList(),
    "others": others.map((x) => x.toJson()).toList(),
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
  const Auction({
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
  final dynamic subCategoryId;  final String sellerId;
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
    dynamic subCategoryId,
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
