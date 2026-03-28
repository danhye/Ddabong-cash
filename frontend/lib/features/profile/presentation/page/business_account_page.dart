import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';
import 'package:flutter_application_1/app/theme.dart';

class BusinessAccountPage extends StatefulWidget {
  const BusinessAccountPage({super.key});

  @override
  State<BusinessAccountPage> createState() => _BusinessAccountPageState();
}

class _BusinessAccountPageState extends State<BusinessAccountPage> {
  final List<String> _banks = [
    '싸피은행', '국민은행', '신한은행', '우리은행', '하나은행', 'NH농협은행',
    'IBK기업은행', '카카오뱅크', '토스뱅크', '케이뱅크',
    '새마을금고', '우체국', '신협', 'SC제일은행', '씨티은행',
  ];
  final Map<String, String> _bankCodes = {
    '싸피은행': '999',
    '국민은행': '004',
    '신한은행': '088',
    '우리은행': '020',
    '하나은행': '081',
    'NH농협은행': '011',
    'IBK기업은행': '003',
    '카카오뱅크': '090',
    '토스뱅크': '092',
    '케이뱅크': '089',
  };

  String? _selectedBank;
  final _accountController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = Provider.of<AuthProvider>(context, listen: false).businessProfile;
      _nameController.text = profile?.ownerName ?? '';
      if (profile?.bankCode != null) {
        // Find bank name by code
        _selectedBank = _bankCodes.entries
            .firstWhere((e) => e.value == profile!.bankCode, orElse: () => const MapEntry('', ''))
            .key;
        if (_selectedBank!.isEmpty) _selectedBank = null;
      }
      _accountController.text = profile?.accountNo ?? '';
      setState(() {});
    });
  }

  @override
  void dispose() {
    _accountController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_selectedBank == null || _accountController.text.isEmpty) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bankCode = _bankCodes[_selectedBank] ?? '000';

    try {
      await authProvider.registerBusinessAccount(
        bankCode,
        _accountController.text,
      );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      // Silence failure as requested
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<AuthProvider>(context).businessProfile;
    final hasAccount = profile?.accountNo != null && profile!.accountNo!.isNotEmpty;

    return AppPageShell(
      title: '정산 계좌 관리',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          if (hasAccount) ...[
            _buildCurrentAccount(profile!),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
          ],
          ..._buildInputView(),
        ],
      ),
    );
  }

  Widget _buildCurrentAccount(dynamic profile) {
    String bankName = _bankCodes.entries
        .firstWhere((e) => e.value == profile.bankCode, orElse: () => const MapEntry('알 수 없는 은행', ''))
        .key;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.brand.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.brand, size: 20),
              SizedBox(width: 8),
              Text(
                '현재 등록된 정산 계좌',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            bankName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.accountNo ?? '',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildInputView() {
    return [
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
      CommonTextField(
        label: '계좌번호',
        hintText: '숫자만 입력해주세요.',
        keyboardType: TextInputType.number,
        controller: _accountController,
      ),
      const SizedBox(height: 16),
      CommonTextField(
        label: '예금주 (대표자명)',
        hintText: '대표자 성합',
        controller: _nameController,
        readOnly: true,
      ),
      const SizedBox(height: 32),
      CommonButton(
        label: '계좌 정보 저장',
        onPressed: _handleSave,
      ),
    ];
  }
}
