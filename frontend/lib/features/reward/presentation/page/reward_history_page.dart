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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardProvider>().fetchRewardHistory();
    });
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

            final totalReward = history?.totalReward ?? 0;
            final transactions = history?.rewards ?? [];

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('총 보유 리워드', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.black54)),
                            const SizedBox(height: 6),
                            Text(
                              '${NumberFormat('#,###').format(totalReward)}원',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('출금 가능 리워드', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.brand)),
                            const SizedBox(height: 6),
                            Text(
                              '${NumberFormat('#,###').format(state.walletBalance ?? 0)}원',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.brand,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('상세 내역', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 12),
                if (transactions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('보상 내역이 없습니다.', style: TextStyle(color: Colors.grey)),
                    ),
                  )
                else
                  ...transactions.expand((tx) => [
                        RewardTransactionTile(transaction: tx),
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
