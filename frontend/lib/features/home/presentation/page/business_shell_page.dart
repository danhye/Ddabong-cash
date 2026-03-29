import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/features/profile/presentation/page/business_profile_page.dart';
import 'package:flutter_application_1/features/order/presentation/page/business_order_history_page.dart';
import 'package:flutter_application_1/features/store/presentation/page/business_store_list_page.dart';

import 'package:flutter_application_1/features/business/presentation/page/business_settlement_page.dart';

class BusinessShellPage extends StatefulWidget {
  const BusinessShellPage({super.key});

  @override
  State<BusinessShellPage> createState() => _BusinessShellPageState();
}

class _BusinessShellPageState extends State<BusinessShellPage> {
  int currentIndex = 0;
  int _refreshCount = 0;

  final pages = [
    const BusinessStoreListPage(),
    const BusinessOrderHistoryPage(),
    const BusinessSettlementPage(),
    const BusinessProfilePage(),
  ];

  final titles = const [
    '매장 관리',
    '주문 내역',
    '정산',
    '마이페이지',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final ownerName = authProvider.businessProfile?.ownerName ?? '점주님';
    
    final displayTitles = [
      titles[0],
      titles[1],
      titles[2],
      currentIndex == 3 ? ownerName : titles[3],
    ];

    return Scaffold(
      appBar: currentIndex == 0 ? null : AppBar(
        title: Text(displayTitles[currentIndex]),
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
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {},
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('매장 추가'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store_outlined), label: '매장'),
          NavigationDestination(icon: Icon(Icons.list_alt_rounded), label: '주문'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), label: '정산'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '내 정보'),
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
