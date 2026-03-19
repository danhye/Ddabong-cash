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
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
                    size: 40,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  '맛있게 주문하고\n리뷰 리워드 받기',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  '블록체인은 뒤에서 자동으로 처리해요. 사용자는 익숙한 배달앱처럼 주문과 리뷰만 하면 됩니다.',
                ),
                const SizedBox(height: 28),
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
                const SizedBox(height: 28),
                const Divider(),
                const SizedBox(height: 20),
                const _PointGuide(
                  icon: Icons.auto_awesome_rounded,
                  title: '자동 지갑 생성',
                  body: '사용자가 지갑 주소를 직접 만들지 않아도 서버가 자동으로 생성합니다.',
                ),
                const SizedBox(height: 16),
                const _PointGuide(
                  icon: Icons.rate_review_outlined,
                  title: '리뷰 계약 기반 보상',
                  body: '리뷰 작성 가능 주문만 미션으로 노출되고, 완료 시 보상이 적립됩니다.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PointGuide extends StatelessWidget {
  const _PointGuide({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: AppColors.brandSoft,
          foregroundColor: AppColors.brand,
          child: Icon(icon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(body),
            ],
          ),
        ),
      ],
    );
  }
}
