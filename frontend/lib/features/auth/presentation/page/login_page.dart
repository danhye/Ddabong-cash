import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';
import 'package:flutter_application_1/features/auth/data/model/role_type.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/auth/presentation/widget/role_selector.dart';
import 'package:flutter_application_1/core/utils/dialog_utils.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  RoleType _selectedRole = RoleType.customer;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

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
                  label: '이메일',
                  hintText: 'example@email.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  label: '비밀번호',
                  hintText: '비밀번호를 입력하세요',
                  obscureText: true,
                  controller: _passwordController,
                ),
                const SizedBox(height: 24),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, child) {
                    return CommonButton(
                      label: authProvider.isLoading ? '로그인 중...' : '로그인',
                      onPressed: authProvider.isLoading
                          ? null
                          : () async {
                              try {
                                await authProvider.login(
                                  _emailController.text,
                                  _passwordController.text,
                                  _selectedRole,
                                );
                                if (context.mounted) {
                                  Navigator.pushReplacementNamed(
                                    context, 
                                    _selectedRole == RoleType.business 
                                        ? AppRoutes.businessMain 
                                        : AppRoutes.main,
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  DialogUtils.showErrorDialog(
                                    context,
                                    message: e.toString(),
                                  );
                                }
                              }
                            },
                    );
                  },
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


