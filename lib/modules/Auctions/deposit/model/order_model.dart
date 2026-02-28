class CreateOrderModel {
  final String orderId;
  final int amount;
  final String currency;
  final String status;

  CreateOrderModel({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.status,
  });

  factory CreateOrderModel.fromJson(Map<String, dynamic> json) {
    return CreateOrderModel(
      orderId: json['id'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? '',
      status: json['status'] ?? '',
    );
  }
}