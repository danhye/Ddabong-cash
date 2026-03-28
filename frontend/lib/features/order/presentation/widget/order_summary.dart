import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.itemsPrice,
    required this.deliveryFee,
    required this.totalPrice,
    this.reward,
  });

  final String itemsPrice;
  final String deliveryFee;
  final String? reward;
  final String totalPrice;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row('메뉴 금액', itemsPrice),
            const SizedBox(height: 10),
            _row('배달비', deliveryFee),
            if (reward != null) ...[
              const SizedBox(height: 10),
              _row('예상 리워드', reward!, valueColor: AppColors.reward),
            ],
            const Divider(height: 28),
            _row(
              '총 결제금액',
              totalPrice,
              isStrong: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool isStrong = false,
    Color? valueColor,
  }) {
    final style = TextStyle(
      fontWeight: isStrong ? FontWeight.w800 : FontWeight.w500,
      color: valueColor,
      fontSize: isStrong ? 17 : 14,
    );

    return Row(
      children: [
        Text(label),
        const Spacer(),
        Text(value, style: style),
      ],
    );
  }
}
