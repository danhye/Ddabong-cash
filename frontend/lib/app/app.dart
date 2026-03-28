import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/features/auth/presentation/page/login_page.dart';
import 'package:flutter_application_1/features/auth/data/model/role_type.dart';
import 'package:flutter_application_1/features/home/presentation/page/main_shell_page.dart';
import 'package:flutter_application_1/features/home/presentation/page/business_shell_page.dart';
import 'package:flutter_application_1/features/store/presentation/provider/store_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:flutter_application_1/features/cart/presentation/provider/cart_provider.dart';
import 'package:flutter_application_1/features/review/presentation/provider/review_provider.dart';
import 'package:flutter_application_1/features/store/presentation/provider/ai_analysis_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/business_order_provider.dart';
import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';
import 'package:flutter_application_1/features/business/presentation/provider/business_settlement_provider.dart';
import 'router.dart';
import 'theme.dart';

class DeliveryRewardApp extends StatelessWidget {
  const DeliveryRewardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => AiAnalysisProvider()),
        ChangeNotifierProvider(create: (_) => BusinessOrderProvider()),
        ChangeNotifierProvider(create: (_) => RewardProvider()),
        ChangeNotifierProvider(create: (_) => BusinessSettlementProvider()),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp(
            title: '리뷰리워드 딜리버리',
            debugShowCheckedModeBanner: false,
            theme: appTheme,
            home: FutureBuilder<bool>(
              future: context.read<AuthProvider>().tryAutoLogin(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.data == true) {
                  final role = context.read<AuthProvider>().role;
                  if (role == RoleType.business) {
                    return const BusinessShellPage();
                  }
                  return const MainShellPage();
                }
                return const LoginPage();
              },
            ),
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}
