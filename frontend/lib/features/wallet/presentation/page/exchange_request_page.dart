import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';

class ExchangeRequestPage extends StatelessWidget {
  const ExchangeRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '환전 신청',
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: const CommonButton(label: '환전 요청하기'),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('보유 리워드', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text(
                  '1,280R',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text('연결 계좌: 국민은행 1234-56-789012 홍길동'),
              ],
            ),
          ),
          SizedBox(height: 16),
          CommonTextField(
            label: '환전할 수량',
            hintText: '예: 400',
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('안내', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text(
                  '• 환전은 서버에서 토큰 소각/정산을 처리합니다.\n'
                  '• 사용자 화면에서는 신청 결과와 입금 상태만 안내합니다.',
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Text(
            '환전 자체는 블록체인 처리와 정산 처리의 조합이므로, 사용자는 지갑 대신 계좌 기준으로 이해하도록 UI를 단순화하는 것이 좋습니다.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
