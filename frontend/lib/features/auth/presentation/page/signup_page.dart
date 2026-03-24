import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  bool _agreedToTerms = false;

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '회원가입',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const CommonTextField(
            label: '이름',
            hintText: '홍길동',
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '이메일',
            hintText: 'example@email.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '비밀번호',
            hintText: '8자 이상 입력',
            obscureText: true,
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '닉네임',
            hintText: '앱에서 표시될 이름',
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '기본 주소',
            hintText: '서울시 강남구 ...',
          ),
          const SizedBox(height: 16),
          const CommonTextField(
            label: '상세 주소',
            hintText: '101동 1203호',
          ),
          const SizedBox(height: 24),
          InkWell(
            onTap: () {
              setState(() {
                _agreedToTerms = !_agreedToTerms;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _agreedToTerms ? AppColors.brandSoft.withOpacity(0.3) : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _agreedToTerms ? AppColors.brand : Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _agreedToTerms ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                    color: _agreedToTerms ? AppColors.brand : Colors.grey[400],
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      '[필수] 서비스 이용약관 및 리워드 자동 적립 동의\n(가입 혜택으로 리워드 보관함이 함께 생성됩니다.)',
                      style: TextStyle(fontSize: 13, height: 1.4, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CommonButton(
            label: '가입 완료',
            onPressed: _agreedToTerms ? () => Navigator.pop(context) : null,
          ),
        ],
      ),
    );
  }
}
