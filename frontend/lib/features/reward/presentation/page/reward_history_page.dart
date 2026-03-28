import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/theme.dart';

import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/section_card.dart';
import '../widget/reward_transaction_tile.dart';

import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class RewardHistoryPage extends StatefulWidget {
  const RewardHistoryPage({super.key});

  @override
  State<RewardHistoryPage> createState() => _RewardHistoryPageState();
}

class _RewardHistoryPageState extends State<RewardHistoryPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<RewardProvider>().fetchRewardHistory();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPageShell(
        title: '리워드 내역',
        child: Consumer<RewardProvider>(
          builder: (context, rewardProvider, child) {
            final state = rewardProvider.state;
            final history = state.rewardHistory;

            if (state.isLoading && history == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.error != null && history == null) {
              return Center(child: Text(state.error!));
            }

            final walletBalance = state.walletBalance ?? 0;
            final rewardTransactions = history?.rewards ?? [];
            final exchangeTransactions = state.exchangeHistory?.exchanges ?? [];

            // Combine and sort transactions by date (descending)
            final allTransactions = [
              ...rewardTransactions.map((tx) => _TransactionItem(
                    date: tx.createdAt,
                    amount: tx.rewardAmount,
                    label: tx.typeLabel,
                    isReward: true,
                    reviewId: tx.reviewId,
                    orderId: tx.orderId,
                  )),
              ...exchangeTransactions.map((tx) => _TransactionItem(
                    date: tx.requestedAt,
                    amount: -tx.exchangeAmount,
                    label: '리워드 환적 (${tx.statusLabel})',
                    isReward: false,
                  )),
            ]..sort((a, b) => b.date.compareTo(a.date));

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '현재 보유 리워드',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${NumberFormat('#,###').format(walletBalance)}원',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brand,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('상세 내역', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 12),
                if (allTransactions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('내역이 없습니다.', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ...allTransactions.expand((tx) => [
                        GestureDetector(
                          onTap: tx.isReward && (tx.reviewId != null || tx.orderId != null)
                              ? () => Navigator.pushNamed(
                                    context,
                                    '/reviews/proof',
                                    arguments: {'reviewId': tx.orderId ?? tx.reviewId},
                                  )
                              : null,
                          behavior: HitTestBehavior.opaque,
                          child: _TransactionTile(item: tx),
                        ),
                        const Divider(height: 1, color: Color(0xFFEEEEEE)),
                      ]),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TransactionItem {
  final DateTime date;
  final int amount;
  final String label;
  final bool isReward;
  final int? reviewId;
  final int? orderId;

  _TransactionItem({
    required this.date,
    required this.amount,
    required this.label,
    required this.isReward,
    this.reviewId,
    this.orderId,
  });
}

class _TransactionTile extends StatelessWidget {
  final _TransactionItem item;

  const _TransactionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final amountText = NumberFormat('#,###').format(item.amount.abs());
    final isPositive = item.amount >= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: isPositive ? AppColors.rewardSoft : AppColors.brandSoft,
        foregroundColor: isPositive ? AppColors.reward : AppColors.brand,
        child: Icon(isPositive ? Icons.south_west_rounded : Icons.north_east_rounded),
      ),
      title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(DateFormat('MM.dd HH:mm').format(item.date)),
      trailing: Text(
        '${isPositive ? '+' : '-'}$amountText원',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: isPositive ? AppColors.reward : AppColors.textPrimary,
        ),
      ),
    );
  }
}
