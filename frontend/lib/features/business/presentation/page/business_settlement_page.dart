import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/business/presentation/provider/business_settlement_provider.dart';
import 'package:flutter_application_1/features/business/data/model/settlement.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:intl/intl.dart';

class BusinessSettlementPage extends StatefulWidget {
  const BusinessSettlementPage({super.key});

  @override
  State<BusinessSettlementPage> createState() => _BusinessSettlementPageState();
}

class _BusinessSettlementPageState extends State<BusinessSettlementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BusinessSettlementProvider>().fetchSettlementHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BusinessSettlementProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.settlements.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null && provider.settlements.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(provider.error!, style: const TextStyle(color: Colors.grey)),
                TextButton(
                  onPressed: () => provider.fetchSettlementHistory(),
                  child: const Text('다시 시도'),
                ),
              ],
            ),
          );
        }

        final settlements = provider.settlements;

        return RefreshIndicator(
          onRefresh: () => provider.fetchSettlementHistory(),
          child: settlements.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: settlements.length,
                  itemBuilder: (context, index) {
                    final settlement = settlements[index];
                    return _SettlementTile(settlement: settlement);
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        Center(
          child: Column(
            children: [
              Icon(Icons.history_rounded, size: 64, color: Colors.grey.shade200),
              const SizedBox(height: 24),
              const Text(
                '정산 내역이 없습니다.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '정산 요청을 하면 이곳에서 확인할 수 있습니다.',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettlementTile extends StatelessWidget {
  final Settlement settlement;

  const _SettlementTile({required this.settlement});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'ko_KR', symbol: '', decimalDigits: 0);
    final dateFormat = DateFormat('yyyy.MM.dd HH:mm');
    
    // Status colors
    Color statusColor;
    String statusText;
    switch (settlement.status) {
      case 'COMPLETED':
        statusColor = AppColors.reward;
        statusText = '지급 완료';
        break;
      case 'FAILED':
        statusColor = AppColors.brand;
        statusText = '정산 실패';
        break;
      default:
        statusColor = Colors.orange;
        statusText = '정산 대기';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              settlement.status == 'COMPLETED' ? Icons.check_rounded : Icons.account_balance_wallet_rounded, 
              color: statusColor, 
              size: 20
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    Text(
                      dateFormat.format(settlement.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${currencyFormat.format(settlement.settlementAmount)}원',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '계좌: ${settlement.accountNo}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
