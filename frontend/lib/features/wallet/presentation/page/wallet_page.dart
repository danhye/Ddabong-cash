import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/reward/presentation/widget/reward_transaction_tile.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/exchange_button.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/wallet_balance_card.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/reward/data/model/reward_transaction_model.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const WalletBalanceCard(balance: '12,800원', pending: '1,200원'),
        const SizedBox(height: 16),
        Row(
          children: [
            ExchangeButton(
              label: '환전 신청',
              icon: Icons.currency_exchange_rounded,
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.exchangeRequest),
            ),
            const SizedBox(width: 12),
            ExchangeButton(
              label: '계좌 관리',
              icon: Icons.account_balance_outlined,
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.exchangeAccount),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              '최근 내역',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.rewardHistory),
              child: const Text('전체 보기'),
            ),
          ],
        ),
        RewardTransactionTile(
          transaction: RewardTransaction(
            rewardTransactionId: 1,
            rewardType: 'REVIEWER',
            rewardAmount: 1500,
            storeName: '메가커피 강남점',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ),
        const Divider(),
        RewardTransactionTile(
          transaction: RewardTransaction(
            rewardTransactionId: 2,
            rewardType: 'LIKER',
            rewardAmount: 500,
            storeName: '배달의민족',
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ),
        const Divider(),
        RewardTransactionTile(
          transaction: RewardTransaction(
            rewardTransactionId: 3,
            rewardType: 'REVIEWER',
            rewardAmount: 1000,
            storeName: '동대문엽기떡볶이',
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ),
      ],
    );
  }
}
