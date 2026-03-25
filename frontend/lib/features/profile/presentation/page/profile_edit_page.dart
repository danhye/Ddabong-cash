import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/auth/data/model/role_type.dart';
import 'package:flutter_application_1/features/auth/data/model/user_update_request.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController = TextEditingController(text: authProvider.customerProfile?.name ?? authProvider.businessProfile?.name ?? '');
    _emailController = TextEditingController(text: authProvider.customerProfile?.email ?? authProvider.businessProfile?.email ?? '');
    _nicknameController = TextEditingController(text: authProvider.customerProfile?.nickname ?? authProvider.businessProfile?.ownerName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isCustomer = authProvider.role == RoleType.customer;

    return AppPageShell(
      title: '내 정보 수정',
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: CommonButton(
          label: '수정 완료',
          isLoading: authProvider.isLoading,
          onPressed: () async {
            try {
              if (isCustomer) {
                await authProvider.updateCustomerProfile(
                  CustomerUpdateRequest(nickname: _nicknameController.text),
                );
              } else {
                await authProvider.updateBusinessProfile(
                  BusinessUpdateRequest(ownerName: _nicknameController.text),
                );
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('정보가 수정되었습니다.')));
                Navigator.pop(context);
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('수정 실패: $e')));
              }
            }
          },
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.brandSoft,
              child: Icon(Icons.person, size: 40, color: AppColors.brand),
            ),
          ),
          const SizedBox(height: 32),
          CommonTextField(
            label: '이름',
            controller: _nameController,
            readOnly: true,
          ),
          const SizedBox(height: 16),
          CommonTextField(
            label: '이메일',
            controller: _emailController,
            readOnly: true,
          ),
          const SizedBox(height: 16),
          CommonTextField(
            label: isCustomer ? '닉네임' : '대표자명',
            controller: _nicknameController,
            hintText: '수정할 이름을 입력하세요',
          ),
        ],
      ),
    );
  }
}
