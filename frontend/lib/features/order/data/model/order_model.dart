class OrderInfo {
  final int orderId;
  final String storeName;
  final int orderAmount;
  final String orderStatus;
  final bool reviewContractAgreed;
  final int rewardPool;
  final int likeQuota;
  final DateTime createdAt;
  final DateTime? deliveredAt;

  OrderInfo({
    required this.orderId,
    required this.storeName,
    required this.orderAmount,
    required this.orderStatus,
    required this.reviewContractAgreed,
    required this.rewardPool,
    required this.likeQuota,
    required this.createdAt,
    this.deliveredAt,
  });

  factory OrderInfo.fromJson(Map<String, dynamic> json) {
    return OrderInfo(
      orderId: json['orderId'],
      storeName: json['storeName'],
      orderAmount: json['orderAmount'],
      orderStatus: json['orderStatus'],
      reviewContractAgreed: json['reviewContractAgreed'] ?? false,
      rewardPool: json['rewardPool'] ?? 0,
      likeQuota: json['likeQuota'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      deliveredAt: json['deliveredAt'] != null 
          ? DateTime.parse(json['deliveredAt']) 
          : null,
    );
  }
}
