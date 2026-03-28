import 'package:flutter/material.dart';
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
        final recentRewards = state.rewardHistory?.rewards ?? [];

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
            if (state.isLoading && recentRewards.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ))
            else if (recentRewards.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('최근 내역이 없습니다.'),
              ))
            else
              ...recentRewards.take(3).map((reward) => Column(
                children: [
                  RewardTransactionTile(transaction: reward),
                  const Divider(height: 1),
                ],
              )).toList(),
          ],
        );
      },
    );
  }
}
