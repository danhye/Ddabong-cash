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
            '✅ 가입과 동시에 리워드를 받을 수 있는 보관함이 자동으로 만들어져요. 복잡한 설정 없이 바로 맛있는 주문을 시작해보세요!',
            style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 24),
          const CommonButton(label: '가입 완료'),
        ],
      ),
    );
  }
}
