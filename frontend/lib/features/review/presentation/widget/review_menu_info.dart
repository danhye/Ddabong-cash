import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/features/review/data/model/review_model.dart';

class ReviewMenuInfo extends StatelessWidget {
  final List<OrderItemInfo> orderItems;
  final bool fullList;

  const ReviewMenuInfo({
    super.key,
    required this.orderItems,
    this.fullList = false,
  });

  @override
  Widget build(BuildContext context) {
    if (orderItems.isEmpty) {
      return Text(
        '주문 내역 정보 없음',
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: fullList ? 13 : 12,
        ),
      );
    }

    String menuText;
    if (fullList) {
      menuText = orderItems.map((m) => m.menuName).join(', ');
    } else {
      final firstName = orderItems[0].menuName;
      menuText = orderItems.length > 1
          ? '$firstName 외 ${orderItems.length - 1}건'
          : firstName;
    }

    return Text(
      menuText,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: fullList ? 13 : 12,
        overflow: TextOverflow.ellipsis,
      ),
      maxLines: fullList ? 3 : 1,
    );
  }
}