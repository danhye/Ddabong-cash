import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/section_card.dart';
import '../widget/reward_transaction_tile.dart';

class RewardHistoryPage extends StatelessWidget {
  const RewardHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '리워드 내역',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('이번 달 요약', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 10),
                Text('적립 1,280R · 환전 신청 400R'),
              ],
            ),
          ),
          SizedBox(height: 16),
          RewardTransactionTile(
            title: '리뷰 작성 보상',
            date: '오늘 18:49',
            amount: '+350R',
            status: '지급 완료',
          ),
          Divider(),
          RewardTransactionTile(
            title: '리뷰 좋아요 보상',
            date: '오늘 21:10',
            amount: '+40R',
            status: '지급 완료',
          ),
          Divider(),
          RewardTransactionTile(
            title: '환전 신청',
            date: '03.18 09:24',
            amount: '-400R',
            status: '입금 대기',
          ),
        ],
      ),
    );
  }
}
