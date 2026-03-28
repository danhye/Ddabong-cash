class AccountModel {
  final int accountId;
  final String bankCode;
  final String bankName;
  final String accountNo;
  final DateTime createdAt;

  AccountModel({
    required this.accountId,
    required this.bankCode,
    required this.bankName,
    required this.accountNo,
    required this.createdAt,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      accountId: json['accountId'],
      bankCode: json['bankCode'],
      bankName: json['bankName'] ?? '',
      accountNo: json['accountNo'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
