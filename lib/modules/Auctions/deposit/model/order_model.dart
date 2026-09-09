class CreateOrderModel {
  final int code;
  final String message;
  final OrderData? data;

  CreateOrderModel({
    required this.code,
    required this.message,
    this.data,
  });

  factory CreateOrderModel.fromJson(Map<String, dynamic> json) {
    return CreateOrderModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? OrderData.fromJson(json['data']) : null,
    );
  }
}

class OrderData {
  final String paymentOrderId;
  final String key;
  final int amount;
  final String currency;
  final String? mobileNo;
  final String fullName;
  final String email;

  OrderData({
    required this.paymentOrderId,
    required this.key,
    required this.amount,
    required this.currency,
    this.mobileNo,
    required this.fullName,
    required this.email,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    return OrderData(
      paymentOrderId: json['paymentOrderId'] ?? '',
      key: json['key'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? '',
      mobileNo: json['mobileNo'],
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
    );
  }
}