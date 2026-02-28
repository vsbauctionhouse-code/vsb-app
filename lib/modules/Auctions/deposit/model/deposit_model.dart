class DepositDetailsModel {
  final int depositAmount;

  DepositDetailsModel({
    required this.depositAmount,
  });

  factory DepositDetailsModel.fromJson(Map<String, dynamic> json) {
    return DepositDetailsModel(
      depositAmount: json['depositAmount'] ?? 0,
    );
  }
}