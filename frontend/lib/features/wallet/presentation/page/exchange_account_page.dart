import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';
import 'package:flutter_application_1/app/theme.dart';

class ExchangeAccountPage extends StatefulWidget {
  const ExchangeAccountPage({super.key});

  @override
  State<ExchangeAccountPage> createState() => _ExchangeAccountPageState();
}

class _ExchangeAccountPageState extends State<ExchangeAccountPage> {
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
  final _authCodeController = TextEditingController();
  bool _isVerifying = false;
  String? _authCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = Provider.of<AuthProvider>(context, listen: false).customerProfile;
      _nameController.text = profile?.name ?? '';
    });
  }

  @override
  void dispose() {
    _accountController.dispose();
    _nameController.dispose();
    _authCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_selectedBank == null || _accountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('은행과 계좌번호를 입력해주세요.')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bankCode = _bankCodes[_selectedBank] ?? '000';

    try {
      final authCode = await authProvider.requestAccountAuth(
        bankCode, 
        _accountController.text,
      );
      _authCode = authCode;

      if (!mounted) return;

      // Step 1: Show alert logic
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('입금 내역 확인'),
          content: Text('[$_selectedBank] 1원 입금 ddabong $_authCode'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isVerifying = true;
                });
              },
              child: const Text('확인'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('인증 요청 실패: $e')),
        );
      }
    }
  }

  Future<void> _handleVerify() async {
    if (_authCodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('인증번호를 입력해주세요.')),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bankCode = _bankCodes[_selectedBank] ?? '000';

    try {
      await authProvider.registerAccount(
        bankCode,
        _accountController.text,
        _authCodeController.text,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('계좌가 성공적으로 등록되었습니다.')),
        );
        // Refresh RewardProvider state to show the new account immediately
        // ignore: use_build_context_synchronously
        context.read<RewardProvider>().fetchRewardHistory();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('계좌 등록 실패: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = Provider.of<AuthProvider>(context).account;
    
    return AppPageShell(
      title: '환전 계좌 관리',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          if (!_isVerifying && account != null) ...[
            _buildCurrentAccount(account),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
          ],
          ...(_isVerifying ? _buildVerifyView() : _buildInputView()),
        ],
      ),
    );
  }

  Widget _buildCurrentAccount(Map<String, dynamic> account) {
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
                '현재 연결된 계좌',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            account['bankName'] ?? '',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            account['accountNo'] ?? '',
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
        hintText: '999로 시작하는 숫자를 입력해주세요.',
        keyboardType: TextInputType.number,
        controller: _accountController,
      ),
      const SizedBox(height: 16),
      CommonTextField(
        label: '예금주',
        hintText: '홍길동',
        controller: _nameController,
      ),
      const SizedBox(height: 32),
      CommonButton(
        label: '인증번호 요청',
        onPressed: _handleSave,
      ),
    ];
  }

  List<Widget> _buildVerifyView() {
    return [
      Center(
        child: Icon(Icons.mark_email_read_outlined, size: 64, color: AppColors.brand),
      ),
      const SizedBox(height: 24),
      const Text(
        'ddabong 뒤의 인증번호를 입력하세요',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(
        '내 계좌로 1원이 입금되었습니다.\n입금자명의 숫자 4자리를 확인해주세요.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
      ),
      const SizedBox(height: 32),
      CommonTextField(
        label: '인증번호',
        hintText: '숫자 4자리 입력',
        keyboardType: TextInputType.number,
        controller: _authCodeController,
      ),
      const SizedBox(height: 32),
      CommonButton(
        label: '인증 완료',
        onPressed: _handleVerify,
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: () {
          setState(() {
            _isVerifying = false;
            _authCodeController.clear();
          });
        },
        child: const Text('정보 다시 입력하기', style: TextStyle(color: Colors.grey)),
      ),
    ];
  }
}
