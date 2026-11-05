class InvoiceHistoryModel {
  InvoiceHistoryModel({
    required this.code,
    required this.message,
    required this.data,
  });

  final num code;
  final String message;
  final List<InvoiceHistoryData> data;

  InvoiceHistoryModel copyWith({
    num? code,
    String? message,
    List<InvoiceHistoryData>? data,
  }) {
    return InvoiceHistoryModel(
      code: code ?? this.code,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory InvoiceHistoryModel.fromJson(Map<String, dynamic> json){
    return InvoiceHistoryModel(
      code: json["code"] ?? 0,
      message: json["message"] ?? "",
      data: json["data"] == null ? [] : List<InvoiceHistoryData>.from(json["data"]!.map((x) => InvoiceHistoryData.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
    "code": code,
    "message": message,
    "data": data.map((x) => x?.toJson()).toList(),
  };

  @override
  String toString(){
    return "$code, $message, $data, ";
  }

}

class InvoiceHistoryData {
  InvoiceHistoryData({
    required this.id,
    required this.invoiceNumber,
    required this.auctionId,
    required this.productId,
    required this.lotId,
    required this.hammerPrice,
    required this.totalAmount,
    required this.invoiceDate,
    required this.invoiceUrl,
    required this.status,
    required this.type,
  });

  final String id;
  final String invoiceNumber;
  final AuctionId? auctionId;
  final ProductId? productId;
  final dynamic lotId;
  final num hammerPrice;
  final num totalAmount;
  final DateTime? invoiceDate;
  final String invoiceUrl;
  final String status;
  final String type;

  InvoiceHistoryData copyWith({
    String? id,
    String? invoiceNumber,
    AuctionId? auctionId,
    ProductId? productId,
    dynamic? lotId,
    num? hammerPrice,
    num? totalAmount,
    DateTime? invoiceDate,
    String? invoiceUrl,
    String? status,
    String? type,
  }) {
    return InvoiceHistoryData(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      auctionId: auctionId ?? this.auctionId,
      productId: productId ?? this.productId,
      lotId: lotId ?? this.lotId,
      hammerPrice: hammerPrice ?? this.hammerPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }

  factory InvoiceHistoryData.fromJson(Map<String, dynamic> json){
    return InvoiceHistoryData(
      id: json["_id"] ?? "",
      invoiceNumber: json["invoiceNumber"] ?? "",
      auctionId: json["auctionId"] == null ? null : AuctionId.fromJson(json["auctionId"]),
      productId: json["productId"] == null ? null : ProductId.fromJson(json["productId"]),
      lotId: json["lotId"],
      hammerPrice: json["hammerPrice"] ?? 0,
      totalAmount: json["totalAmount"] ?? 0,
      invoiceDate: DateTime.tryParse(json["invoiceDate"] ?? ""),
      invoiceUrl: json["invoiceUrl"] ?? "",
      status: json["status"] ?? "",
      type: json["type"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "invoiceNumber": invoiceNumber,
    "auctionId": auctionId?.toJson(),
    "productId": productId?.toJson(),
    "lotId": lotId,
    "hammerPrice": hammerPrice,
    "totalAmount": totalAmount,
    "invoiceDate": invoiceDate?.toIso8601String(),
    "invoiceUrl": invoiceUrl,
    "status": status,
    "type": type,
  };

  @override
  String toString(){
    return "$id, $invoiceNumber, $auctionId, $productId, $lotId, $hammerPrice, $totalAmount, $invoiceDate, $invoiceUrl, $status, $type, ";
  }

}

class AuctionId {
  AuctionId({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  AuctionId copyWith({
    String? id,
    String? title,
  }) {
    return AuctionId(
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }

  factory AuctionId.fromJson(Map<String, dynamic> json){
    return AuctionId(
      id: json["_id"] ?? "",
      title: json["title"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "title": title,
  };

  @override
  String toString(){
    return "$id, $title, ";
  }

}

class ProductId {
  ProductId({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.sellPrice,
  });

  final String id;
  final String productName;
  final List<String> productPhotos;
  final num sellPrice;

  ProductId copyWith({
    String? id,
    String? productName,
    List<String>? productPhotos,
    num? sellPrice,
  }) {
    return ProductId(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      productPhotos: productPhotos ?? this.productPhotos,
      sellPrice: sellPrice ?? this.sellPrice,
    );
  }

  factory ProductId.fromJson(Map<String, dynamic> json){
    return ProductId(
      id: json["_id"] ?? "",
      productName: json["productName"] ?? "",
      productPhotos: json["productPhotos"] == null ? [] : List<String>.from(json["productPhotos"]!.map((x) => x)),
      sellPrice: json["sellPrice"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "productName": productName,
    "productPhotos": productPhotos.map((x) => x).toList(),
    "sellPrice": sellPrice,
  };

  @override
  String toString(){
    return "$id, $productName, $productPhotos, $sellPrice, ";
  }

}

/*
{
	"code": 200,
	"message": "History fetched successfully",
	"data": [
		{
			"_id": "6aec459417cb7b8c62fa933a",
			"invoiceNumber": "VSB-1793869200500",
			"auctionId": {
				"_id": "6aec444238f1514c6c3a760a",
				"title": "test auction 6"
			},
			"productId": {
				"_id": "69fb26fca908eee5136844a2",
				"productName": "NECKLACE",
				"productPhotos": [
					"https://api.vsbauctionhouse.online/uploads/products/1778067196216-612416291.jpg"
				],
				"sellPrice": 50000
			},
			"lotId": null,
			"hammerPrice": 50000,
			"totalAmount": 59000,
			"invoiceDate": "2026-11-05T09:00:00.501Z",
			"invoiceUrl": "https://api.vsbauctionhouse.online/invoices/invoice_VSB-1793869200500.pdf",
			"status": "GENERATED",
			"type": "INVOICE_HISTORY"
		}
	]
}*/