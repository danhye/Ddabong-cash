import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/section_card.dart';
import '../../../store/presentation/widget/store_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const categories = [
    ('치킨', Icons.set_meal_rounded),
    ('피자', Icons.local_pizza_outlined),
    ('한식', Icons.rice_bowl_outlined),
    ('카페', Icons.local_cafe_outlined),
    ('디저트', Icons.icecream_outlined),
    ('1인분', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final featuredStores = [
      {
        'name': '바삭한 옛날통닭',
        'rating': '4.9',
        'eta': '24~34분',
        'fee': '배달비 2,000원',
        'reward': '주문 1만원당 120R',
      },
      {
        'name': '마라공방 강남점',
        'rating': '4.8',
        'eta': '18~28분',
        'fee': '배달비 무료',
        'reward': '리뷰 작성 시 350R',
      },
      {
        'name': '초밥한판',
        'rating': '4.7',
        'eta': '30~40분',
        'fee': '배달비 1,500원',
        'reward': '좋아요 보상 가능',
      },
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionCard(
          child: Row(
            children: [
              Icon(Icons.location_on_outlined),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '서울시 강남구 테헤란로 152, 101동 1203호',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.pushNamed(context, AppRoutes.storeList),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(Icons.search_rounded),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '가게명, 메뉴명으로 검색',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                onTap: () => Navigator.pushNamed(context, AppRoutes.storeList),
                child: Ink(
                  width: 76,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(category.$2, size: 26),
                      const SizedBox(height: 10),
                      Text(
                        category.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF7B17), Color(0xFFFFA14A)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '리뷰 쓰고 리워드 받기',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '지갑은 서버가 자동 생성해요. 사용자는 주문하고 리뷰만 쓰면 됩니다.',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brand,
                ),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewMissions),
                child: const Text('내 리뷰 미션 보기'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(
              '지금 인기 가게',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.storeList),
              child: const Text('전체 보기'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...featuredStores.map(
          (store) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: StoreCard(
              name: store['name']!,
              rating: store['rating']!,
              eta: store['eta']!,
              fee: store['fee']!,
              rewardLabel: store['reward']!,
              onTap: () => Navigator.pushNamed(context, AppRoutes.storeDetail),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '서비스 안내',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8),
              Text(
                '• 리뷰 보상은 주문별 리뷰 계약 기준으로 지급됩니다.\n'
                '• 블록체인 지갑 생성과 보관은 서버가 자동 처리합니다.\n'
                '• 사용자는 리워드 내역과 환전만 관리하면 됩니다.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
