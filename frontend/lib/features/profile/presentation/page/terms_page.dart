import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_page_shell.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '서비스 약관',
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text('제 1 조 (목적)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 8),
          Text(
            '본 약관은 회사가 제공하는 서비스의 이용과 관련하여 회사와 회원 간의 권리, 의무 및 책임사항, 기타 필요한 사항을 규정함을 목적으로 합니다.',
            style: TextStyle(height: 1.5, color: Colors.black87),
          ),
          SizedBox(height: 24),
          Text('제 2 조 (리워드 안내)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 8),
          Text(
            '1. 리뷰 이벤트 참여 시 블록체인 기반의 리워드가 계정으로 지급됩니다.\n'
            '2. 리워드는 사용자가 원할 때 현금으로 환전 신청이 가능합니다.\n'
            '3. 부정한 방법으로 리워드를 취득한 경우 회사는 이를 회수할 수 있습니다.',
            style: TextStyle(height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
