import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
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
        SectionCard(
          child: Row(
            children: [
              const CircleAvatar(radius: 28, child: Icon(Icons.person_outline)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authProvider.customerProfile?.nickname ?? 
                      authProvider.businessProfile?.ownerName ?? 
                      '사용자',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authProvider.customerProfile?.email ?? 
                      authProvider.businessProfile?.email ?? 
                      'email@example.com',
                    ),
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
          onPressed: () {
            // Implement logout
            authProvider.logout();
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
          },
          child: const Text('로그아웃'),
        ),
      ],
    );
  }
}
