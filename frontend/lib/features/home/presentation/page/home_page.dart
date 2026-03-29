import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/store/presentation/widget/store_card.dart';
import 'package:flutter_application_1/features/store/presentation/provider/store_provider.dart';
import 'package:flutter_application_1/features/store/data/model/store_model.dart';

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
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().fetchStores();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<StoreProvider>().fetchStores(keyword: query);
        setState(() {
          _searchQuery = query;
        });
      }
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
              SectionCard(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.addressManage),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          Provider.of<AuthProvider>(context).customerProfile?.defaultAddress ?? 
                          Provider.of<AuthProvider>(context).businessProfile?.name ?? 
                          '주소를 설정해주세요',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: const InputDecoration(
                    icon: Icon(Icons.search_rounded, color: Colors.black54),
                    hintText: '가게명, 메뉴명으로 검색',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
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
        Consumer<StoreProvider>(
          builder: (context, storeProvider, child) {
            final allStores = storeProvider.state.stores;
            final filteredStores = allStores.where((store) {
              final categoryMatch = _selectedCategory == '전체' || store.storeCategory == _selectedCategory;
              final searchMatch = _searchQuery.isEmpty || store.storeName.contains(_searchQuery);
              return categoryMatch && searchMatch;
            }).toList();

            if (storeProvider.state.isLoading && filteredStores.isEmpty) {
              return const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (filteredStores.isEmpty) {
              return const SliverFillRemaining(
                child: Center(child: Text('검색 결과가 없습니다.')),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: filteredStores.length,
                itemBuilder: (context, index) {
                  final store = filteredStores[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StoreCard(
                      name: store.storeName,
                      rating: '4.9', // placeholder
                      eta: '25~35분', // placeholder
                      fee: '배달비 2,000원', // placeholder
                      rewardLabel: '주문 1만원당 ${store.storeRewardAmount}원',
                      imageUrl: store.storeImage,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.storeDetail,
                        arguments: store.storeId,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
