import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/section_card.dart';

class ReviewProofPage extends StatelessWidget {
  const ReviewProofPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '리뷰 계약 증빙',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('계약 상태', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.verified_rounded, color: AppColors.reward),
                    SizedBox(width: 8),
                    Text('완료 및 온체인 반영'),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('온체인 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                _InfoRow(label: '리뷰 계약 ID', value: '#RC-202503-1024'),
                _InfoRow(label: '트랜잭션 해시', value: '0x8c91...a41f'),
                _InfoRow(label: '컨트랙트 주소', value: '0x13b0...ef91'),
                _InfoRow(label: '블록 기록 시각', value: '2025-03-19 18:49:03'),
              ],
            ),
          ),
          SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('리워드 적립 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                _InfoRow(label: '적립 수량', value: '+350R'),
                _InfoRow(label: '보관 방식', value: '서버 관리 지갑'),
                _InfoRow(label: '사용자 액션', value: '리워드 내역/환전만 관리'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
