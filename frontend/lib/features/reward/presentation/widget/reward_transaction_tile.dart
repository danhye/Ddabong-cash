import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class RewardTransactionTile extends StatelessWidget {
  const RewardTransactionTile({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.status,
  });

  final String title;
  final String date;
  final String amount;
  final String status;

  @override
  Widget build(BuildContext context) {
    final isPositive = amount.startsWith('+');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      leading: CircleAvatar(
        backgroundColor: isPositive ? AppColors.rewardSoft : AppColors.brandSoft,
        foregroundColor: isPositive ? AppColors.reward : AppColors.brand,
        child: Icon(isPositive ? Icons.south_west_rounded : Icons.north_east_rounded),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('$date · $status'),
      trailing: Text(
        amount,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: isPositive ? AppColors.reward : AppColors.textPrimary,
        ),
      ),
    );
  }
}
