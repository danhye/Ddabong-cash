import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/features/store/presentation/widget/store_card.dart';
import 'package:flutter_application_1/features/store/presentation/provider/store_provider.dart';
import 'package:provider/provider.dart';

class StoreListPage extends StatelessWidget {
  const StoreListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stores = [
      ('바삭한 옛날통닭', '4.9', '24~34분', '배달비 2,000원', '주문 1만원당 1,200원 적립'),
      ('마라공방 강남점', '4.8', '18~28분', '배달비 무료', '리뷰 작성 시 3,500원'),
      ('초밥한판', '4.7', '30~40분', '배달비 1,500원', '좋아요 시 최대 2,000원'),
      ('포케앤샐러드', '4.8', '16~22분', '배달비 1,000원', '건강식 리뷰 1,500원'),
      ('김치찜연구소', '4.6', '25~35분', '배달비 500원', '리뷰 1건당 3,000원'),
    ];

    return AppPageShell(
      title: '가게 목록',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: '가게명, 메뉴명으로 검색',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                _FilterChip(label: '추천순', selected: true),
                SizedBox(width: 8),
                _FilterChip(label: '배달 빠른순'),
                SizedBox(width: 8),
                _FilterChip(label: '별점 높은순'),
                SizedBox(width: 8),
                _FilterChip(label: '리워드 많은순'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer<StoreProvider>(
              builder: (context, storeProvider, child) {
                final stores = storeProvider.state.stores;

                if (storeProvider.state.isLoading && stores.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (stores.isEmpty) {
                  return const Center(child: Text('가게 정보가 없습니다.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: stores.length,
                  itemBuilder: (context, index) {
                    final store = stores[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StoreCard(
                        name: store.storeName,
                        rating: '4.9',
                        eta: '25~35분',
                        fee: '배달비 2,000원',
                        rewardLabel: store.rewardDescription ??
                            '주문 1만원당 ${store.storeRewardAmount}원',
                        imageUrl: store.storeImage,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.storeDetail,
                          arguments: store.storeId,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: selected,
      onSelected: (_) {},
      label: Text(label),
      selectedColor: AppColors.brandSoft,
      checkmarkColor: AppColors.brand,
    );
  }
}
