import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/section_card.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final menus = [
      ('내 정보 수정', AppRoutes.profileEdit),
      ('기본 주소 관리', AppRoutes.addressManage),
      ('환전 계좌 관리', AppRoutes.exchangeAccount),
      ('알림 설정', ''),
      ('서비스 약관', AppRoutes.terms),
      ('고객센터', ''),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const SectionCard(
          child: Row(
            children: [
              CircleAvatar(radius: 28, child: Icon(Icons.person_outline)),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('홍길동', style: TextStyle(fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('foodlover@email.com'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...menus.map(
          (menu) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () {
                if (menu.$2.isNotEmpty) {
                  Navigator.pushNamed(context, menu.$2);
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: SectionCard(
                child: Row(
                  children: [
                    Expanded(child: Text(menu.$1)),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
          ),
          onPressed: () {},
          child: const Text('회원 탈퇴'),
        ),
      ],
    );
  }
}
