import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/store/presentation/widget/menu_item_tile.dart';
import 'package:flutter_application_1/features/store/presentation/provider/store_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/cart/presentation/provider/cart_provider.dart';
import 'package:flutter_application_1/features/cart/data/model/cart_model.dart';
import 'package:flutter_application_1/features/review/presentation/provider/review_provider.dart';
import 'package:flutter_application_1/features/store/presentation/provider/ai_analysis_provider.dart';
import 'package:flutter_application_1/features/store/presentation/widget/ai_review_insight_card.dart';
import 'package:flutter_application_1/features/review/presentation/widget/review_menu_info.dart';
import 'package:flutter_application_1/shared/widgets/full_page_image_viewer.dart';
import 'package:flutter_application_1/features/review/data/model/review_model.dart';

class StoreDetailPage extends StatefulWidget {
  const StoreDetailPage({super.key});

  @override
  State<StoreDetailPage> createState() => _StoreDetailPageState();
}

class _StoreDetailPageState extends State<StoreDetailPage> {
  bool _isReviewEventParticipating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('StoreDetailPage: initState addPostFrameCallback');
      final args = ModalRoute.of(context)!.settings.arguments;
      print('StoreDetailPage: arguments type: ${args.runtimeType}, value: $args');
      
      if (args is int) {
        final storeId = args;
        context.read<StoreProvider>().fetchStoreDetail(storeId);
        context.read<ReviewProvider>().fetchStoreReviews(storeId, size: 3);
        
        // Initialize participation state from CartProvider
        setState(() {
          _isReviewEventParticipating = context.read<CartProvider>().reviewContractAgreed;
        });
      } else {
        print('StoreDetailPage: ERROR - storeId is not an int: $args');
      }
    });
  }

  void _addToCart(dynamic store, dynamic menu) {
    context.read<CartProvider>().addToCart(CartItem(
      menuId: menu.menuId,
      menuName: menu.menuName,
      price: menu.price,
      storeId: store.storeId,
      storeName: store.storeName,
      storeRewardAmount: store.storeRewardAmount,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, child) {
        final state = storeProvider.state;
        final store = state.selectedStore;
        final menus = state.menus;

        if (state.isLoading && store == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (store == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('가게 정보')),
            body: const Center(child: Text('가게 정보를 불러올 수 없습니다.')),
          );
        }

        return Consumer<CartProvider>(
          builder: (context, cartProvider, child) {
            final cartCount = cartProvider.itemCount;
            return Scaffold(
              appBar: AppBar(
                title: Text(store.storeName),
                actions: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.orderCreate),
                        icon: const Icon(Icons.shopping_cart_outlined),
                      ),
                      if (cartCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: AppColors.brand,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Text(
                              '$cartCount',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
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
                            image: store.storeImage != null
                                ? DecorationImage(
                                    image: NetworkImage(store.storeImage!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: store.storeImage == null
                              ? const Center(
                                  child: Icon(Icons.restaurant_menu_rounded, size: 72),
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          store.storeName,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text('⭐ 4.9 · ${store.storeTel}'),
                        const SizedBox(height: 4),
                        Text('${store.storeDefaultAddress} ${store.storeDetailAddress ?? ""}'),
                        const SizedBox(height: 16),
                        AiReviewInsightCard(storeId: store.storeId),
                        const SizedBox(height: 16),
                        Consumer<ReviewProvider>(
                          builder: (context, reviewProvider, child) {
                            final reviews = reviewProvider.state.storeReviews;
                            final isLoading = reviewProvider.state.isLoading;

                            if (isLoading && reviews.isEmpty) {
                              return const SizedBox(
                                height: 120,
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }

                            if (reviewProvider.state.errorMessage != null) {
                              return SizedBox(
                                height: 120,
                                child: Center(child: Text(reviewProvider.state.errorMessage!, style: const TextStyle(color: Colors.red))),
                              );
                            }
                            if (reviews.isEmpty) {
                              return const SizedBox(
                                height: 120,
                                child: Center(child: Text('첫 리뷰를 작성해주세요!')),
                              );
                            }

                            return SizedBox(
                              height: 160,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: reviews.length,
                                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                                      itemBuilder: (context, index) {
                                        final review = reviews[index];
                                        return InkWell(
                                          onTap: () => Navigator.pushNamed(
                                            context,
                                            AppRoutes.reviewList,
                                            arguments: {
                                              'storeId': store.storeId,
                                              'orderId': reviewProvider.state.orderId,
                                            },
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          child: Ink(
                                            width: 280,
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(color: AppColors.border),
                                            ),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text('⭐ ${review.rating?.toDouble() ?? 0.0}',
                                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        review.reviewContent,
                                                        style: const TextStyle(color: Colors.black87),
                                                        maxLines: 2,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      const SizedBox(height: 8),
                                                      ReviewMenuInfo(orderItems: review.orderItems, fullList: false,),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                GestureDetector(
                                                  onTap: () {
                                                    if (review.images.isNotEmpty) {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) => FullPageImageViewer(
                                                            images: review.images,
                                                            initialIndex: 0,
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 64,
                                                    height: 64,
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[100],
                                                      borderRadius: BorderRadius.circular(8),
                                                      image: review.images.isNotEmpty
                                                          ? DecorationImage(
                                                              image: NetworkImage(review.images.first),
                                                              fit: BoxFit.cover,
                                                            )
                                                          : null,
                                                    ),
                                                    child: review.images.isEmpty ? const Icon(Icons.fastfood, color: Colors.black26) : null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                    },
                                  ),
                                  ),
                                  const SizedBox(width: 12),
                                  InkWell(
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.reviewList,
                                      arguments: {
                                        'storeId': store.storeId,
                                        'orderId': reviewProvider.state.orderId,
                                      },
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Ink(
                                      width: 48,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(color: AppColors.border),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.black54),
                                          SizedBox(height: 4),
                                          Text('전체',
                                              style: TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.brandSoft.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.brandSoft),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.redeem_rounded, color: AppColors.brand),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  store.rewardDescription ?? '리뷰 이벤트 참여하고 리워드 받기',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                              ),
                              Checkbox(
                                value: _isReviewEventParticipating,
                                onChanged: (val) {
                                  final newValue = val ?? false;
                                  setState(() {
                                    _isReviewEventParticipating = newValue;
                                  });
                                  context.read<CartProvider>().setReviewContractAgreed(newValue);
                                },
                                activeColor: AppColors.brand,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Text(
                              '메뉴',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (menus.where((m) => m.menuStatus != 'STOP').isEmpty)
                          const Center(child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: Text('등록된 메뉴가 없습니다.'),
                          ))
                        else
                          ...menus.where((m) => m.menuStatus != 'STOP').map(
                            (menu) => Column(
                              children: [
                                MenuItemTile(
                                  name: menu.menuName,
                                  description: '',
                                  price: '${menu.price.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}원',
                                  isSoldOut: menu.menuStatus == 'SOLDOUT',
                                  onAdd: () => _addToCart(store, menu),
                                  imageUrl: menu.menuImage,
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
              bottomNavigationBar: cartCount > 0 ? SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.orderCreate),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$cartCount',
                                style: const TextStyle(
                                  color: AppColors.brand,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '장바구니 보기',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                        Text(
                          '${cartProvider.totalAmount.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")}원',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ) : null,
            );
          },
        );
      },
    );
  }
}

class _AiKeywordChip extends StatelessWidget {
  const _AiKeywordChip({required this.label, required this.isPositive});

  final String label;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isPositive ? const Color(0xFF1A237E).withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPositive ? const Color(0xFF1A237E).withOpacity(0.3) : Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isPositive ? Icons.thumb_up_alt_rounded : Icons.thumb_down_alt_rounded, size: 12, color: isPositive ? const Color(0xFF1A237E) : Colors.red),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: isPositive ? const Color(0xFF1A237E) : Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
