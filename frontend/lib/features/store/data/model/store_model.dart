import 'package:flutter_application_1/core/config/env.dart';

class StoreInfo {
  final int storeId;
  final String storeName;
  final String? storeImage;
  final String storeDefaultAddress;
  final String storeStatus;
  final String storeCategory;
  final int storeRewardAmount;
  final String? rewardDescription;

  StoreInfo({
    required this.storeId,
    required this.storeName,
    this.storeImage,
    required this.storeDefaultAddress,
    required this.storeStatus,
    required this.storeCategory,
    required this.storeRewardAmount,
    this.rewardDescription,
  });

  factory StoreInfo.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['storeImage'];
    if (imageUrl != null && imageUrl.startsWith('/uploads')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return StoreInfo(
      storeId: json['storeId'],
      storeName: json['storeName'],
      storeImage: imageUrl,
      storeDefaultAddress: json['storeDefaultAddress'],
      storeStatus: json['storeStatus'],
      storeCategory: json['storeCategory'],
      storeRewardAmount: json['storeRewardAmount'],
      rewardDescription: json['rewardDescription'],
    );
  }
}

class StoreDetail {
  final int storeId;
  final String storeName;
  final String? storeImage;
  final String storeTel;
  final String storeDefaultAddress;
  final String? storeDetailAddress;
  final String storeStatus;
  final String storeCategory;
  final int storeRewardAmount;
  final String? rewardDescription;

  StoreDetail({
    required this.storeId,
    required this.storeName,
    this.storeImage,
    required this.storeTel,
    required this.storeDefaultAddress,
    this.storeDetailAddress,
    required this.storeStatus,
    required this.storeCategory,
    required this.storeRewardAmount,
    this.rewardDescription,
  });

  factory StoreDetail.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['storeImage'];
    if (imageUrl != null && imageUrl.startsWith('/uploads')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return StoreDetail(
      storeId: json['storeId'],
      storeName: json['storeName'],
      storeImage: imageUrl,
      storeTel: json['storeTel'],
      storeDefaultAddress: json['storeDefaultAddress'],
      storeDetailAddress: json['storeDetailAddress'],
      storeStatus: json['storeStatus'],
      storeCategory: json['storeCategory'],
      storeRewardAmount: json['storeRewardAmount'],
      rewardDescription: json['rewardDescription'],
    );
  }
}

class MenuInfo {
  final int menuId;
  final String menuName;
  final String? menuImage;
  final int price;
  final String menuStatus;

  MenuInfo({
    required this.menuId,
    required this.menuName,
    this.menuImage,
    required this.price,
    required this.menuStatus,
  });

  factory MenuInfo.fromJson(Map<String, dynamic> json) {
    String? imageUrl = json['menuImage'];
    if (imageUrl != null && imageUrl.startsWith('/uploads')) {
      imageUrl = '${Env.baseUrl}$imageUrl';
    }

    return MenuInfo(
      menuId: json['menuId'],
      menuName: json['menuName'],
      menuImage: imageUrl,
      price: json['price'],
      menuStatus: json['menuStatus'],
    );
  }
}
