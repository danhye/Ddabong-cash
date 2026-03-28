import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../../../../app/router.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';

class ExchangeRequestPage extends StatefulWidget {
  const ExchangeRequestPage({super.key});

  @override
  State<ExchangeRequestPage> createState() => _ExchangeRequestPageState();
}

class _ExchangeRequestPageState extends State<ExchangeRequestPage> {
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardProvider>().fetchRewardHistory();
    });
  }

  Future<void> _handleExchange() async {
    final rewardProvider = context.read<RewardProvider>();
    final state = rewardProvider.state;

    // 1. Check if account is linked
    if (state.linkedAccount == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('계좌 연결 필요', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('환전을 위한 계좌가 연결되어 있지 않습니다. 계좌 관리 페이지에서 계좌를 먼저 연결해 주세요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.exchangeAccount);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brand),
              child: const Text('계좌 연결하러 가기', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }

    // 2. Validate amount
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('환전할 금액을 입력해 주세요.')),
      );
      return;
    }

    final amount = int.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('올바른 금액을 입력해 주세요.')),
      );
      return;
    }

    if (amount > (state.walletBalance ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('보유한 리워드보다 많은 금액은 환전할 수 없습니다.')),
      );
      return;
    }

    // 3. Request exchange
    final success = await rewardProvider.requestExchange(amount);
    if (success && mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('환전 신청 완료', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('${NumberFormat('#,###').format(amount)}원 환전 신청이 완료되었습니다.\n등록된 계좌( ${state.linkedAccount!.bankName} ${state.linkedAccount!.accountNo} )로 입금될 예정입니다.'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to reward page
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brand),
              child: const Text('확인', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error ?? '환전 신청에 실패했습니다.')),
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RewardProvider>(
      builder: (context, rewardProvider, child) {
        final state = rewardProvider.state;
        final walletBalance = state.walletBalance ?? 0;
        final account = state.linkedAccount;

        return AppPageShell(
          title: '환전 신청',
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: CommonButton(
              label: '환전 요청하기',
              onPressed: state.isLoading ? null : _handleExchange,
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('출금 가능 금액', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      '${NumberFormat('#,###').format(walletBalance)}원',
                      style: const TextStyle(color: AppColors.brand, fontSize: 32, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.account_balance_outlined, size: 20, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            account != null 
                              ? '연결 계좌: ${account.bankName} ${account.accountNo}'
                              : '연결된 계좌가 없습니다.',
                            style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CommonTextField(
                controller: _amountController,
                label: '환전할 금액을 입력해주세요',
                hintText: '예: 10000',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }
}
