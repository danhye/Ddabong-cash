import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/reward/presentation/widget/reward_transaction_tile.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/exchange_button.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/wallet_balance_card.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';
import 'package:intl/intl.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardProvider>().fetchRewardHistory(size: 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RewardProvider>(
      builder: (context, rewardProvider, child) {
        final state = rewardProvider.state;
        final walletBalance = state.walletBalance ?? 0;
        final rewardTransactions = state.rewardHistory?.rewards ?? [];
        final exchangeTransactions = state.exchangeHistory?.exchanges ?? [];

        // Combine and sort transactions by date (descending)
        final combinedHistory = [
          ...rewardTransactions.map((tx) => _TransactionItem(
                date: tx.createdAt,
                amount: tx.rewardAmount,
                label: tx.typeLabel,
                isReward: true,
              )),
          ...exchangeTransactions.map((tx) => _TransactionItem(
                date: tx.requestedAt,
                amount: -tx.exchangeAmount,
                label: '리워드 환적 (${tx.statusLabel})',
                isReward: false,
              )),
        ]..sort((a, b) => b.date.compareTo(a.date));

        final displayHistory = combinedHistory.take(3).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            WalletBalanceCard(
              balance: '${NumberFormat('#,###').format(walletBalance)}원',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ExchangeButton(
                    label: '환전 신청',
                    icon: Icons.currency_exchange_rounded,
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.exchangeRequest),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ExchangeButton(
                    label: '계좌 관리',
                    icon: Icons.account_balance_outlined,
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.exchangeAccount),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  '최근 내역',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.rewardHistory),
                  child: const Text('전체 보기'),
                ),
              ],
            ),
            if (state.isLoading && displayHistory.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ))
            else if (displayHistory.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('최근 내역이 없습니다.'),
              ))
            else
              ...displayHistory.map((item) => Column(
                children: [
                  _TransactionTile(item: item),
                  const Divider(height: 1),
                ],
              )).toList(),
          ],
        );
      },
    );
  }
}

class _TransactionItem {
  final DateTime date;
  final int amount;
  final String label;
  final bool isReward;

  _TransactionItem({
    required this.date,
    required this.amount,
    required this.label,
    required this.isReward,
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
