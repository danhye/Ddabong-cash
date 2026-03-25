import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';

class ExchangeAccountPage extends StatefulWidget {
  const ExchangeAccountPage({super.key});

  @override
  State<ExchangeAccountPage> createState() => _ExchangeAccountPageState();
}

class _ExchangeAccountPageState extends State<ExchangeAccountPage> {
  final List<String> _banks = [
    '국민은행', '신한은행', '우리은행', '하나은행', 'NH농협은행',
    'IBK기업은행', '카카오뱅크', '토스뱅크', '케이뱅크',
    '새마을금고', '우체국', '신협', 'SC제일은행', '씨티은행',
  ];
  String? _selectedBank;

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '환전 계좌 관리',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          const Text(
            '은행명',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black54),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              elevation: 3,
              hint: const Text('은행 선택', style: TextStyle(color: Colors.black45, fontSize: 14, fontWeight: FontWeight.bold)),
              value: _selectedBank,
              items: _banks.map((bank) {
                return DropdownMenuItem(
                  value: bank,
                  child: Text(bank, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black87)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedBank = value;
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '계좌번호',
            hintText: '숫자만 입력 (- 제외)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          CommonTextField(
            label: '예금주',
            hintText: '홍길동',
            controller: TextEditingController(
              text: Provider.of<AuthProvider>(context, listen: false).customerProfile?.name ?? 
                    Provider.of<AuthProvider>(context, listen: false).businessProfile?.name ?? 
                    '',
            ),
          ),
          const SizedBox(height: 32),
          const CommonButton(label: '계좌 저장'),
        ],
      ),
    );
  }
}
