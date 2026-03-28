import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../data/model/reward_transaction_model.dart';
import 'package:intl/intl.dart';

class RewardTransactionTile extends StatelessWidget {
  const RewardTransactionTile({
    super.key,
    required this.transaction,
  });

  final RewardTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final amountText = NumberFormat('#,###').format(transaction.rewardAmount);
    final isPositive = transaction.rewardAmount >= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      leading: CircleAvatar(
        backgroundColor: isPositive ? AppColors.rewardSoft : AppColors.brandSoft,
        foregroundColor: isPositive ? AppColors.reward : AppColors.brand,
        child: Icon(isPositive ? Icons.south_west_rounded : Icons.north_east_rounded),
      ),
      title: Text(transaction.typeLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('${DateFormat('MM.dd HH:mm').format(transaction.createdAt)} · 지급 완료'),
      trailing: Text(
        '${isPositive ? '+' : ''}$amountText원',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: isPositive ? AppColors.reward : AppColors.textPrimary,
        ),
      ),
    );
  }
}
