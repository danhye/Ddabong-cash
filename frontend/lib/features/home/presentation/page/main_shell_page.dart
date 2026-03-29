import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/features/order/presentation/page/order_history_page.dart';
import 'package:flutter_application_1/features/profile/presentation/page/profile_page.dart';
import 'package:flutter_application_1/features/wallet/presentation/page/wallet_page.dart';
import 'package:flutter_application_1/features/home/presentation/page/home_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int currentIndex = 0;
  int _refreshCount = 0;

  final pages = const [
    HomePage(),
    OrderHistoryPage(),
    WalletPage(),
    ProfilePage(),
  ];

  final titles = const [
    '홈',
    '주문내역',
    '리워드',
    '마이페이지',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.customerProfile?.nickname ?? 
                     authProvider.businessProfile?.ownerName ?? 
                     '마이페이지';
    
    final displayTitles = [
      titles[0],
      titles[1],
      titles[2],
      currentIndex == 3 ? userName : titles[3],
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(displayTitles[currentIndex]),
        actions: [
          if (currentIndex == 0)
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: KeyedSubtree(
              key: ValueKey('${currentIndex}_$_refreshCount'),
              child: pages[currentIndex],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: '홈'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: '주문내역'),
          NavigationDestination(icon: Icon(Icons.savings_outlined), label: '리워드'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '마이페이지'),
        ],
        onDestinationSelected: (value) {
          setState(() {
            currentIndex = value;
            _refreshCount++;
          });
        },
      ),
    );
  }
}
