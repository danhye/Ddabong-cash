class WalletBalance {
  final int? walletId;
  final String? walletAddress;
  final int balance;
  final DateTime? updatedAt;

  WalletBalance({
    this.walletId,
    this.walletAddress,
    this.balance = 0,
    this.updatedAt,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      walletId: json['walletId'],
      walletAddress: json['walletAddress'],
      balance: json['balance'] ?? 0,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
}
