import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class DeliveryRewardApp extends StatelessWidget {
  const DeliveryRewardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '리뷰리워드 딜리버리',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
