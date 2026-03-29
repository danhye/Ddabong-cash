import 'package:flutter_application_1/core/config/env.dart';

class OrderInfo {
  final int orderId;
  final int storeId;
  final String storeName;
  final String? storeImage;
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
    this.storeImage,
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
    String? imageUrl = json['storeImage'] ?? json['store_image'];
    if (imageUrl != null && imageUrl.startsWith('/') && !imageUrl.startsWith('http')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return OrderInfo(
      orderId: (json['orderId'] ?? json['order_id'] ?? 0) as int,
      storeId: int.tryParse((json['storeId'] ?? json['store_id'] ?? 0).toString()) ?? 0,
      storeName: json['storeName'] ?? json['store_name'] ?? '',
      storeImage: imageUrl,
      orderAmount: (json['orderAmount'] ?? json['order_amount'] ?? 0) as int,
      orderStatus: (json['orderStatus'] ?? json['order_status'] ?? ''),
      reviewContractAgreed: (json['reviewContractAgreed'] ?? json['review_contract_agreed'] ?? false) as bool,
      rewardPool: (json['rewardPool'] ?? json['reward_pool'] ?? 0) as int,
      likeQuota: (json['likeQuota'] ?? json['like_quota'] ?? 0) as int,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
      isReviewed: (json['isReviewed'] ?? json['is_reviewed'] ?? false) as bool,
      deliveredAt: (json['deliveredAt'] ?? json['delivered_at']) != null 
          ? DateTime.parse(json['deliveredAt'] ?? json['delivered_at']) 
          : null,
    );
  }
}

class OrderDetail {
  final int orderId;
  final int storeId;
  final String storeName;
  final String? storeImage;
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
    this.storeImage,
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
    String? imageUrl = json['storeImage'] ?? json['store_image'];
    if (imageUrl != null && imageUrl.startsWith('/') && !imageUrl.startsWith('http')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return OrderDetail(
      orderId: (json['orderId'] ?? json['order_id'] ?? 0) as int,
      storeId: (json['storeId'] ?? json['store_id'] ?? 0) as int,
      storeName: json['storeName'] ?? json['store_name'] ?? '',
      storeImage: imageUrl,
      orderAmount: (json['orderAmount'] ?? json['order_amount'] ?? 0) as int,
      orderStatus: (json['orderStatus'] ?? json['order_status'] ?? ''),
      reviewContractAgreed: (json['reviewContractAgreed'] ?? json['review_contract_agreed'] ?? false) as bool,
      rewardPool: (json['rewardPool'] ?? json['reward_pool'] ?? 0) as int,
      likeQuota: (json['likeQuota'] ?? json['like_quota'] ?? 0) as int,
      deliveredAt: (json['deliveredAt'] ?? json['delivered_at']) != null 
          ? DateTime.parse(json['deliveredAt'] ?? json['delivered_at']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? json['created_at']),
      isReviewed: (json['isReviewed'] ?? json['is_reviewed'] ?? false) as bool,
      orderItems: (json['orderItems'] as List)
          .map((e) => OrderDetailItem.fromJson(e))
          .toList(),
    );
  }
}

class OrderDetailItem {
  final int menuId;
  final String menuName;
  final String? menuImage;
  final int price;
  final int quantity;

  OrderDetailItem({
    required this.menuId,
    required this.menuName,
    this.menuImage,
    required this.price,
    required this.quantity,
  });

  factory OrderDetailItem.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['menuImage'] ?? json['menu_image'];
    if (imageUrl != null && imageUrl.startsWith('/') && !imageUrl.startsWith('http')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return OrderDetailItem(
      menuId: json['menuId'],
      menuName: json['menuName'],
      menuImage: imageUrl,
      price: json['price'],
      quantity: json['quantity'].toInt(),
    );
  }
}
