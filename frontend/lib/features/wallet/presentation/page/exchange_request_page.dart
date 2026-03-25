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
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('출금 가능 금액', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text(
                  '12,800원',
                  style: TextStyle(color: AppColors.brand, fontSize: 32, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 6),
                Text('연결 계좌: 국민은행 1234-56-789012 홍길동', style: TextStyle(color: Colors.black87)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const CommonTextField(
            label: '환전할 금액을 입력해주세요',
            hintText: '예: 10000',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
