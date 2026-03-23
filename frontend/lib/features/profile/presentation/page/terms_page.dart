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
          Text('서비스 이용약관', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          Text(
            '제1조 (목적)\n본 약관은 회사가 제공하는 배달 및 리뷰 리워드 서비스(이하 "서비스")의 이용과 관련하여 회사와 회원 간의 권리, 의무 및 책임사항을 규정함을 목적으로 합니다.\n\n'
            '제2조 (용어의 정의)\n'
            '1. "회원"이란 본 약관에 따라 서비스에 접속하여 회사가 제공하는 서비스를 받는 자를 말합니다.\n'
            '2. "리워드"란 회원이 리뷰 작성 등 특정 활동을 완료했을 때 지급되는 블록체인 기반의 가상 자산을 말합니다.\n\n'
            '제3조 (서비스의 제공 및 변경)\n'
            '1. 회사는 회원에게 배달 음식 주문, 리뷰 작성 및 리워드 지급 서비스를 제공합니다.\n'
            '2. 회사는 운영상, 기술상의 필요에 따라 제공하고 있는 서비스를 변경할 수 있습니다.\n\n'
            '제4조 (회원의 의무)\n'
            '1. 회원은 서비스 이용과 관련하여 타인의 명의를 도용하거나 부정하게 거래해서는 안 됩니다.\n'
            '2. 허위 리뷰 작성이나 어뷰징 행위 적발 시 리워드 회수 및 서비스 이용이 제한될 수 있습니다.\n\n'
            '제5조 (리워드의 지급 및 환전)\n'
            '1. 리워드는 회사가 정한 기준에 따라 지급되며, 블록체인 네트워크를 통해 환전 지갑으로 전송 및 신청이 가능합니다.\n'
            '2. 블록체인 네트워크 특성 상 환전 완료 시간은 네트워크 혼잡도에 따라 달라질 수 있으며, 환전까지 영업일 기준 1~3일이 소요될 수 있습니다.\n\n'
            '제6조 (면책 조항)\n'
            '회사는 천재지변, 블록체인 네트워크 장애, 통신 장애 등 불가항력적인 외부 사유로 인해 서비스를 제공할 수 없는 경우에는 그 책임이 면제됩니다.',
            style: TextStyle(height: 1.6, fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
