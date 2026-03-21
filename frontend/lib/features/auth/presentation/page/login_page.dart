import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).size.height * 0.15,
                24,
                24,
              ),
              children: [
                Center(
                  child: Image.asset(
                    'assets/A108_logo.png',
                    width: 150,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '맛있게 주문하고 리뷰 리워드 받기',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),
                const CommonTextField(
                  label: '이메일',
                  hintText: 'example@email.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                const CommonTextField(
                  label: '비밀번호',
                  hintText: '비밀번호를 입력하세요',
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                CommonButton(
                  label: '로그인',
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.main),
                ),
                const SizedBox(height: 12),
                CommonSecondaryButton(
                  label: '회원가입',
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


