import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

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
          const Text(
            '회원가입 시 서버가 보상 지갑을 자동으로 생성합니다. 사용자는 지갑 비밀번호나 시드 문구를 직접 관리하지 않습니다.',
          ),
          const SizedBox(height: 24),
          const CommonButton(label: '가입 완료'),
        ],
      ),
    );
  }
}
