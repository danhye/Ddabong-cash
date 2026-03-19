import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../shared/widgets/section_card.dart';
import '../../../reward/presentation/widget/reward_transaction_tile.dart';
import '../widget/exchange_button.dart';
import '../widget/wallet_balance_card.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const WalletBalanceCard(balance: '1,280R', pending: '120R'),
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
        const SizedBox(height: 16),
        const SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('리워드 사용 방식', style: TextStyle(fontWeight: FontWeight.w800)),
              SizedBox(height: 8),
              Text(
                '1) 리뷰/좋아요 보상 적립 → 2) 서버 지갑 보관 → 3) 내 계좌로 환전 신청',
              ),
            ],
          ),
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
          amount: '+350R',
          status: '지급 완료',
        ),
        const Divider(),
        const RewardTransactionTile(
          title: '리뷰 좋아요 보상',
          date: '오늘 21:10',
          amount: '+40R',
          status: '지급 완료',
        ),
        const Divider(),
        const RewardTransactionTile(
          title: '환전 신청',
          date: '03.18 09:24',
          amount: '-400R',
          status: '입금 대기',
        ),
      ],
    );
  }
}
