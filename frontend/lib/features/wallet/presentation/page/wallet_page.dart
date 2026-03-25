import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/reward/presentation/widget/reward_transaction_tile.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/exchange_button.dart';
import 'package:flutter_application_1/features/wallet/presentation/widget/wallet_balance_card.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';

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
        const RewardTransactionTile(
          title: '리뷰 작성 보상',
          date: '오늘 18:49',
          amount: '+1,500원',
          status: '지급 완료',
        ),
        const Divider(),
        const RewardTransactionTile(
          title: '리뷰 좋아요 보상',
          date: '오늘 21:10',
          amount: '+500원',
          status: '지급 완료',
        ),
        const Divider(),
        const RewardTransactionTile(
          title: '환전 신청',
          date: '03.18 09:24',
          amount: '-10,000원',
          status: '입금 대기',
        ),
      ],
    );
  }
}
