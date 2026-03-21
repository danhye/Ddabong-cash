import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/section_card.dart';
import '../../../store/presentation/widget/store_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const categories = [
    ('전체', Icons.apps_rounded),
    ('치킨', Icons.set_meal_rounded),
    ('피자', Icons.local_pizza_outlined),
    ('한식', Icons.rice_bowl_outlined),
    ('카페', Icons.local_cafe_outlined),
    ('디저트', Icons.icecream_outlined),
    ('1인분', Icons.person_outline),
  ];

  String _selectedCategory = '전체';
  List<Map<String, String>> _stores = [];
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMoreStores();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMoreStores();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
      _stores.clear();
    });
    _loadMoreStores();
  }

  void _loadMoreStores() {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final newStores = List.generate(5, (index) {
        final total = _stores.length + index + 1;
        final prefix = _selectedCategory == '전체' ? '인기' : _selectedCategory;
        return {
          'name': '$prefix 맛집 $total호점',
          'rating': (4.0 + (total % 10) / 10).toStringAsFixed(1),
          'eta': '${20 + (total % 5) * 5}~${30 + (total % 5) * 5}분',
          'fee': total % 3 == 0 ? '배달비 무료' : '배달비 2,000원',
          'reward': '주문 1만원당 120R',
        };
      });
      setState(() {
        _stores.addAll(newStores);
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverList.list(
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.brandSoft.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF1A237E),
                    width: 1.5,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '리뷰 이벤트',
                      style: TextStyle(
                        color: Color(0xFF1A237E),
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6),
                    Text(
                      '리뷰이벤트에 참여하시면 리워드를 받을 수 있습니다.\n리워드는 이후에 현금으로 돌려받으실 수 있어요!',
                      style: TextStyle(color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                  ],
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
                    final isSelected = _selectedCategory == category.$1;
                    return InkWell(
                      onTap: () => _onCategorySelected(category.$1),
                      child: Ink(
                        width: 76,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.brandSoft : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.brand : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category.$2,
                              size: 26,
                              color: isSelected ? AppColors.brand : Colors.black87,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              category.$1,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: isSelected ? AppColors.brand : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: _stores.length,
            itemBuilder: (context, index) {
              final store = _stores[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoreCard(
                  name: store['name']!,
                  rating: store['rating']!,
                  eta: store['eta']!,
                  fee: store['fee']!,
                  rewardLabel: store['reward']!,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.storeDetail),
                ),
              );
            },
          ),
        ),
        if (_isLoading)
          const SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverToBoxAdapter(
            child: SectionCard(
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
          ),
        ),
      ],
    );
  }
}
