import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/store/presentation/widget/menu_item_tile.dart';

class StoreDetailPage extends StatefulWidget {
  const StoreDetailPage({super.key});

  @override
  State<StoreDetailPage> createState() => _StoreDetailPageState();
}

class _StoreDetailPageState extends State<StoreDetailPage> {
  int _cartItemCount = 0;
  int _currentTotal = 0;
  bool _isReviewEventParticipating = false;

  void _addToCart(int price) {
    setState(() {
      _cartItemCount++;
      _currentTotal += price;
    });
  }

  @override
  Widget build(BuildContext context) {
    final menus = const [
      ('옛날통닭 한 마리', '바삭하고 담백한 시그니처 메뉴', 18000),
      ('양념 반 / 후라이드 반', '가장 많이 찾는 반반 구성', 21000),
      ('순살 양념치킨', '먹기 편한 순살 + 특제 소스', 22000),
      ('치즈볼 5개', '사이드 인기 메뉴', 5500),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('바삭한 옛날통닭'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.orderCreate),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (_cartItemCount > 0)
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
                      '$_cartItemCount',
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.brandSoft.withOpacity(0.6),
                        AppColors.brandSoft.withOpacity(0.2),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF1A237E).withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A237E).withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF1A237E), Colors.blue],
                            ).createShader(bounds),
                            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'AI 리뷰 인사이트',
                            style: TextStyle(
                              color: Color(0xFF1A237E),
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _AiKeywordChip(label: '양 많아요', isPositive: true),
                          _AiKeywordChip(label: '배달 빨라요', isPositive: true),
                          _AiKeywordChip(label: '바삭해요', isPositive: true),
                          _AiKeywordChip(label: '사장님 친절해요', isPositive: true),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '✨ 최근 320건의 리뷰를 분석해봤어요!\n"튀김옷이 얇고 너무 바삭해서 맛있어요", "양이 많아서 가성비가 최고예요", "무엇보다 사장님이 친절하세요" 라는 의견이 압도적으로 많았습니다.',
                        style: TextStyle(
                          color: Colors.black87,
                          height: 1.5,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: 3,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final reviews = [
                              ('너무 맛있어요! 튀김옷이 바삭하고 양도 괜찮네요. 👍', '⭐ 5.0'),
                              ('가성비 최고! 무난하게 맛있는 집이에요. 배달도 빨라서 더 좋았습니다.', '⭐ 4.8'),
                              ('치즈볼이 진짜 맛있어요. 은근 중독성 있어서 계속 손이 갑니다.', '⭐ 4.9'),
                            ];
                            return Container(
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
                                        Text(reviews[index].$2, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        const SizedBox(height: 8),
                                        Text(
                                          reviews[index].$1,
                                          style: const TextStyle(color: Colors.black87),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.fastfood, color: Colors.black26),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => Navigator.pushNamed(context, AppRoutes.reviewList),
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
                              Text('전체', style: TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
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
                      const Expanded(
                        child: Text(
                          '리뷰 이벤트 참여하고 리워드 받기',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      Checkbox(
                        value: _isReviewEventParticipating,
                        onChanged: (val) {
                          setState(() {
                            _isReviewEventParticipating = val ?? false;
                          });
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
                ...menus.map(
                  (menu) => Column(
                    children: [
                      MenuItemTile(
                        name: menu.$1,
                        description: menu.$2,
                        price: '${menu.$3.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원',
                        onAdd: () => _addToCart(menu.$3),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (_cartItemCount > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_cartItemCount',
                          style: const TextStyle(
                            color: AppColors.brand,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    const Text(
                      '장바구니 보기',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  _cartItemCount > 0
                      ? '${_currentTotal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원'
                      : '0원',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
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
