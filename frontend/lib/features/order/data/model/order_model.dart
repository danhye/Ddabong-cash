class OrderInfo {
  final int orderId;
  final int storeId;
  final String storeName;
  final int orderAmount;
  final String orderStatus;
  final bool reviewContractAgreed;
  final int rewardPool;
  final int likeQuota;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final bool isReviewed;

  OrderInfo({
    required this.orderId,
    required this.storeId,
    required this.storeName,
    required this.orderAmount,
    required this.orderStatus,
    required this.reviewContractAgreed,
    required this.rewardPool,
    required this.likeQuota,
    required this.createdAt,
    required this.isReviewed,
    this.deliveredAt,
  });

  factory OrderInfo.fromJson(Map<String, dynamic> json) {
    print('DEBUG: OrderInfo JSON: $json');
    return OrderInfo(
      orderId: json['orderId'],
      storeId: int.tryParse((json['storeId'] ?? json['store_id'] ?? 0).toString()) ?? 0,
      storeName: json['storeName'] ?? '',
      orderAmount: json['orderAmount'],
      orderStatus: json['orderStatus'],
      reviewContractAgreed: json['reviewContractAgreed'] ?? false,
      rewardPool: json['rewardPool'] ?? 0,
      likeQuota: json['likeQuota'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      isReviewed: json['isReviewed'] ?? false,
      deliveredAt: json['deliveredAt'] != null 
          ? DateTime.parse(json['deliveredAt']) 
          : null,
    );
  }
}

class OrderDetail {
  final int orderId;
  final int storeId;
  final String storeName;
  final int orderAmount;
  final String orderStatus;
  final bool reviewContractAgreed;
  final int rewardPool;
  final int likeQuota;
  final DateTime? deliveredAt;
  final DateTime createdAt;
  final bool isReviewed;
  final List<OrderDetailItem> orderItems;

  OrderDetail({
    required this.orderId,
    required this.storeId,
    required this.storeName,
    required this.orderAmount,
    required this.orderStatus,
    required this.reviewContractAgreed,
    required this.rewardPool,
    required this.likeQuota,
    required this.createdAt,
    required this.isReviewed,
    required this.orderItems,
    this.deliveredAt,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    return OrderDetail(
      orderId: json['orderId'],
      storeId: json['storeId'],
      storeName: json['storeName'],
      orderAmount: json['orderAmount'],
      orderStatus: json['orderStatus'],
      reviewContractAgreed: json['reviewContractAgreed'] ?? false,
      rewardPool: json['rewardPool'] ?? 0,
      likeQuota: json['likeQuota'] ?? 0,
      deliveredAt: json['deliveredAt'] != null 
          ? DateTime.parse(json['deliveredAt']) 
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      isReviewed: json['isReviewed'] ?? false,
      orderItems: (json['orderItems'] as List)
          .map((e) => OrderDetailItem.fromJson(e))
          .toList(),
    );
  }
}

class OrderDetailItem {
  final int menuId;
  final String menuName;
  final int price;
  final int quantity;

  OrderDetailItem({
    required this.menuId,
    required this.menuName,
    required this.price,
    required this.quantity,
  });

  factory OrderDetailItem.fromJson(Map<String, dynamic> json) {
    return OrderDetailItem(
      menuId: json['menuId'],
      menuName: json['menuName'],
      price: json['price'],
      quantity: json['quantity'],
    );
  }
}
