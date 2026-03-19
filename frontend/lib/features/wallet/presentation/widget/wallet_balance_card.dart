import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.pending,
  });

  final String balance;
  final String pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F9D58), Color(0xFF45B97C)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '출금 가능 리워드',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            balance,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '정산 대기: $pending',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 6),
          const Text(
            '지갑 주소 생성/보관은 서버가 자동 처리합니다.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
