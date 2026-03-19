import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';

class ExchangeAccountPage extends StatelessWidget {
  const ExchangeAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '환전 계좌 관리',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          SectionCard(
            child: Text(
              '연결된 계좌는 /api/consumers/me/exchange-account 엔드포인트로 조회/등록합니다.',
            ),
          ),
          SizedBox(height: 16),
          CommonTextField(
            label: '은행명',
            hintText: '예: 국민은행',
          ),
          SizedBox(height: 16),
          CommonTextField(
            label: '계좌번호',
            hintText: '숫자만 입력',
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 16),
          CommonTextField(
            label: '예금주',
            hintText: '홍길동',
          ),
          SizedBox(height: 24),
          CommonButton(label: '계좌 저장'),
        ],
      ),
    );
  }
}
