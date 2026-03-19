import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/section_card.dart';
import '../widget/menu_item_tile.dart';

class StoreDetailPage extends StatelessWidget {
  const StoreDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final menus = const [
      ('옛날통닭 한 마리', '바삭하고 담백한 시그니처 메뉴', '18,000원'),
      ('양념 반 / 후라이드 반', '가장 많이 찾는 반반 구성', '21,000원'),
      ('순살 양념치킨', '먹기 편한 순살 + 특제 소스', '22,000원'),
      ('치즈볼 5개', '사이드 인기 메뉴', '5,500원'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('바삭한 옛날통닭'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewList),
            icon: const Icon(Icons.rate_review_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Center(
                    child: Icon(Icons.restaurant_menu_rounded, size: 72),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '바삭한 옛날통닭',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text('⭐ 4.9 · 최소주문 14,000원 · 24~34분'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _InfoChip(label: '배달비 2,000원'),
                    _InfoChip(label: '리뷰 작성 시 350R'),
                    _InfoChip(label: '좋아요 보상 가능'),
                  ],
                ),
                const SizedBox(height: 16),
                const SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '리뷰 리워드 안내',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '이 주문은 리뷰 계약 기반 리워드 대상이에요. 주문 후 배달 완료되면 리뷰 미션이 자동으로 생성되고, 작성 완료 시 서버 지갑으로 리워드가 적립됩니다.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      '메뉴',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewList),
                      child: const Text('리뷰 보기'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...menus.map(
                  (menu) => Column(
                    children: [
                      MenuItemTile(
                        name: menu.$1,
                        description: menu.$2,
                        price: menu.$3,
                        onAdd: () {},
                      ),
                      const Divider(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.orderCreate),
            child: const Text('주문서 보기'),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}
