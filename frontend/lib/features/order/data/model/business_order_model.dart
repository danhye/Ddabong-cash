class BusinessOrderSummary {
  final int orderId;
  final int storeId;
  final String storeName;
  final int customerId;
  final String customerNickname;
  final int orderAmount;
  final String orderStatus;
  final bool reviewContractAgreed;
  final int likeQuota;
  final int rewardPool;
  final List<BusinessOrderItemInfo> orderItems;
  final DateTime createdAt;

  BusinessOrderSummary({
    required this.orderId,
    required this.storeId,
    required this.storeName,
    required this.customerId,
    required this.customerNickname,
    required this.orderAmount,
    required this.orderStatus,
    required this.reviewContractAgreed,
    required this.likeQuota,
    required this.rewardPool,
    required this.orderItems,
    required this.createdAt,
  });

  factory BusinessOrderSummary.fromJson(Map<String, dynamic> json) {
    return BusinessOrderSummary(
      orderId: json['orderId'],
      storeId: json['storeId'],
      storeName: json['storeName'],
      customerId: json['customerId'],
      customerNickname: json['customerNickname'],
      orderAmount: json['orderAmount'],
      orderStatus: json['orderStatus'],
      reviewContractAgreed: json['reviewContractAgreed'] ?? false,
      likeQuota: json['likeQuota'] ?? 0,
      rewardPool: json['rewardPool'] ?? 0,
      orderItems: (json['orderItems'] as List)
          .map((e) => BusinessOrderItemInfo.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class BusinessOrderItemInfo {
  final int orderItemId;
  final int menuId;
  final String menuName;
  final int price;
  final int quantity;

  BusinessOrderItemInfo({
    required this.orderItemId,
    required this.menuId,
    required this.menuName,
    required this.price,
    required this.quantity,
  });

  factory BusinessOrderItemInfo.fromJson(Map<String, dynamic> json) {
    return BusinessOrderItemInfo(
      orderItemId: json['orderItemId'],
      menuId: json['menuId'],
      menuName: json['menuName'],
      price: json['price'],
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}
