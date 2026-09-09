class PurchaseBuyNowModelDart {
  PurchaseBuyNowModelDart({
    required this.code,
    required this.message,
    required this.data,
  });

  final num code;
  final String message;
  final Data? data;

  PurchaseBuyNowModelDart copyWith({
    num? code,
    String? message,
    Data? data,
  }) {
    return PurchaseBuyNowModelDart(
      code: code ?? this.code,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory PurchaseBuyNowModelDart.fromJson(Map<String, dynamic> json){
    return PurchaseBuyNowModelDart(
      code: json["code"] ?? 0,
      message: json["message"] ?? "",
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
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

}

class Data {
  Data({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.buyNowId,
    required this.key,
    required this.mobileNo,
    required this.fullName,
    required this.email,
  });

  final String orderId;
  final num amount;
  final String currency;
  final String buyNowId;
  final String key;
  final dynamic mobileNo;
  final String fullName;
  final String email;

  Data copyWith({
    String? orderId,
    num? amount,
    String? currency,
    String? buyNowId,
    String? key,
    dynamic mobileNo,
    String? fullName,
    String? email,
  }) {
    return Data(
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      buyNowId: buyNowId ?? this.buyNowId,
      key: key ?? this.key,
      mobileNo: mobileNo ?? this.mobileNo,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
    );
  }

  factory Data.fromJson(Map<String, dynamic> json){
    return Data(
      orderId: json["orderId"] ?? "",
      amount: json["amount"] ?? 0,
      currency: json["currency"] ?? "",
      buyNowId: json["buyNowId"] ?? "",
      key: json["key"] ?? "",
      mobileNo: json["mobileNo"],
      fullName: json["fullName"] ?? "",
      email: json["email"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    "orderId": orderId,
    "amount": amount,
    "currency": currency,
    "buyNowId": buyNowId,
    "key": key,
    "mobileNo": mobileNo,
    "fullName": fullName,
    "email": email,
  };

  @override
  String toString(){
    return "$orderId, $amount, $currency, $buyNowId, $key, $mobileNo, $fullName, $email, ";
  }

}

/*
{
	"code": 200,
	"message": "Order created",
	"data": {
		"orderId": "order_TZoj2IxkKZ0nmq",
		"amount": 100000,
		"currency": "INR",
		"buyNowId": "6aa0e995dcf6b4b2985eca40",
		"key": "rzp_test_TZ47H158gQcJ87",
		"mobileNo": null,
		"fullName": "Saqib Saifi",
		"email": "saqibsaifi@corewave.io"
	}
}*/