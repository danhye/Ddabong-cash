import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../order/presentation/page/order_history_page.dart';
import '../../../profile/presentation/page/profile_page.dart';
import '../../../review/presentation/page/review_mission_page.dart';
import '../../../wallet/presentation/page/wallet_page.dart';
import 'home_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int currentIndex = 0;

  final pages = const [
    HomePage(),
    OrderHistoryPage(),
    ReviewMissionPage(),
    WalletPage(),
    ProfilePage(),
  ];

  final titles = const [
    '홈',
    '주문내역',
    '리뷰 미션',
    '리워드',
    '마이',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[currentIndex]),
        actions: [
          if (currentIndex == 0)
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          if (currentIndex == 3)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.rewardSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    '서버 지갑 자동 관리',
                    style: TextStyle(
                      color: AppColors.reward,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: IndexedStack(
              index: currentIndex,
              children: pages,
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: '홈'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: '주문'),
          NavigationDestination(icon: Icon(Icons.rate_review_outlined), label: '미션'),
          NavigationDestination(icon: Icon(Icons.savings_outlined), label: '리워드'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '마이'),
        ],
        onDestinationSelected: (value) {
          setState(() => currentIndex = value);
        },
      ),
    );
  }
}
