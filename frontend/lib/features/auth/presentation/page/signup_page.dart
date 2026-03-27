import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';
import 'package:flutter_application_1/features/auth/data/model/role_type.dart';
import 'package:flutter_application_1/features/auth/data/model/signup_request.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/auth/presentation/widget/role_selector.dart';
import 'package:flutter_application_1/core/utils/dialog_utils.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  RoleType _selectedRole = RoleType.customer;
  bool _agreedToTerms = false;

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _phone1Controller = TextEditingController();
  final _phone2Controller = TextEditingController();
  final _phone3Controller = TextEditingController();
  final _defaultAddressController = TextEditingController();
  final _detailAddressController = TextEditingController();
  final _businessNumberController = TextEditingController();
  final _ownerNameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nicknameController.dispose();
    _phone1Controller.dispose();
    _phone2Controller.dispose();
    _phone3Controller.dispose();
    _defaultAddressController.dispose();
    _detailAddressController.dispose();
    _businessNumberController.dispose();
    _ownerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '회원가입',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          RoleSelector(
            selectedRole: _selectedRole,
            onRoleChanged: (role) {
              setState(() {
                _selectedRole = role;
              });
            },
          ),
          const SizedBox(height: 24),
          CommonTextField(
            label: '이름',
            hintText: '홍길동',
            controller: _nameController,
          ),
          const SizedBox(height: 16),
          CommonTextField(
            label: '이메일',
            hintText: 'example@email.com',
            keyboardType: TextInputType.emailAddress,
            controller: _emailController,
          ),
          const SizedBox(height: 16),
          CommonTextField(
            label: '비밀번호',
            hintText: '8자 이상 입력',
            obscureText: true,
            controller: _passwordController,
          ),
          const SizedBox(height: 16),
          if (_selectedRole == RoleType.customer) ...[
            CommonTextField(
              label: '닉네임',
              hintText: '앱에서 표시될 이름',
              controller: _nicknameController,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CommonTextField(
                    label: '연락처',
                    hintText: '010',
                    keyboardType: TextInputType.phone,
                    controller: _phone1Controller,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 24, 8, 0),
                  child: Text('-'),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: TextField(
                      controller: _phone2Controller,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(hintText: '0000'),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 24, 8, 0),
                  child: Text('-'),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: TextField(
                      controller: _phone3Controller,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(hintText: '0000'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CommonTextField(
              label: '기본 주소',
              hintText: '서울시 강남구 ...',
              controller: _defaultAddressController,
            ),
            const SizedBox(height: 16),
            CommonTextField(
              label: '상세 주소',
              hintText: '101동 1203호',
              controller: _detailAddressController,
            ),
          ] else if (_selectedRole == RoleType.business) ...[
            CommonTextField(
              label: '사업자등록번호',
              hintText: '000-00-00000',
              controller: _businessNumberController,
            ),
            const SizedBox(height: 16),
            CommonTextField(
              label: '대표자명',
              hintText: '대표자 성명을 입력하세요',
              controller: _ownerNameController,
            ),
          ],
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
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return CommonButton(
                label: authProvider.isLoading ? '처리 중...' : '가입 완료',
                onPressed: (_agreedToTerms && !authProvider.isLoading)
                    ? () async {
                        try {
                          if (_selectedRole == RoleType.customer) {
                            await authProvider.signupCustomer(
                              CustomerSignupRequest(
                                email: _emailController.text,
                                password: _passwordController.text,
                                name: _nameController.text,
                                nickname: _nicknameController.text,
                                phone1: _phone1Controller.text,
                                phone2: _phone2Controller.text,
                                phone3: _phone3Controller.text,
                                defaultAddress: _defaultAddressController.text,
                                detailAddress: _detailAddressController.text,
                              ),
                            );
                          } else {
                            await authProvider.signupBusiness(
                              BusinessSignupRequest(
                                email: _emailController.text,
                                password: _passwordController.text,
                                name: _nameController.text,
                                businessNumber: _businessNumberController.text,
                                ownerName: _ownerNameController.text,
                              ),
                            );
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('회원가입 성공!')),
                            );
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          if (context.mounted) {
                            DialogUtils.showErrorDialog(
                              context,
                              message: e.toString(),
                            );
                          }
                        }
                      }
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}
