class Settlement {
  final int settlementId;
  final int settlementAmount;
  final String bankCode;
  final String accountNo;
  final String status;
  final DateTime createdAt;

  Settlement({
    required this.settlementId,
    required this.settlementAmount,
    required this.bankCode,
    required this.accountNo,
    required this.status,
    required this.createdAt,
  });

  factory Settlement.fromJson(Map<String, dynamic> json) {
    return Settlement(
      settlementId: json['settlementId'],
      settlementAmount: json['settlementAmount'],
      bankCode: json['bankCode'],
      accountNo: json['accountNo'],
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
