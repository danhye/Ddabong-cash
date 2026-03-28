import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/profile/presentation/page/business_account_page.dart';
import 'package:provider/provider.dart';

class BusinessProfilePage extends StatelessWidget {
  const BusinessProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final menus = [
      ('매장 정보 수정', AppRoutes.profileEdit, null),
      ('계좌 관리', '', const BusinessAccountPage()),
      ('정산 내역 관리', '', null),
      ('서비스 약관', AppRoutes.terms, null),
      ('고객센터', '', null),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SectionCard(
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28, 
                backgroundColor: AppColors.brandSoft,
                child: Icon(Icons.storefront_outlined, color: AppColors.brand),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authProvider.businessProfile?.ownerName ?? '점주님',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      authProvider.businessProfile?.email ?? 'email@example.com',
                      style: const TextStyle(color: AppColors.textSecondary),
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
                if (menu.$3 != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => menu.$3!),
                  );
                } else if (menu.$2.isNotEmpty) {
                  Navigator.pushNamed(context, menu.$2);
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: SectionCard(
                child: Row(
                  children: [
                    Expanded(child: Text(menu.$1)),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () async {
            await authProvider.logout();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
            }
          },
          child: const Text('로그아웃'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('회원 탈퇴'),
                content: const Text('정말로 탈퇴하시겠습니까? 매장 정보와 정산 내역이 모두 삭제됩니다.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('취소'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await authProvider.deactivate();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context, 
                          AppRoutes.login, 
                          (route) => false,
                        );
                      }
                    },
                    child: const Text('탈퇴', style: TextStyle(color: AppColors.danger)),
                  ),
                ],
              ),
            );
          },
          child: const Text(
            '회원 탈퇴',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
