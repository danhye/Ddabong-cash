import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/common_button.dart';
import 'package:flutter_application_1/shared/widgets/common_text_field.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_item_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_summary.dart';

import 'package:flutter_application_1/features/cart/presentation/provider/cart_provider.dart';
import 'package:flutter_application_1/features/cart/data/model/cart_model.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';

class OrderCreatePage extends StatelessWidget {
  const OrderCreatePage({super.key});

  String _formatPrice(int price) {
    return '${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final cartItems = cartProvider.items;
        final itemsPrice = cartProvider.totalAmount;
        const deliveryFee = 2000;
        final totalPrice = itemsPrice + (itemsPrice > 0 ? deliveryFee : 0);
        
        // Calculate reward based on store's actual reward amount
        final storeRewardAmount = cartItems.isNotEmpty ? cartItems.first.storeRewardAmount : 0;
        final likeQuota = itemsPrice ~/ 10000;
        final expectedReward = likeQuota * storeRewardAmount;

        return Scaffold(
          appBar: AppBar(title: const Text('주문하기')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                  children: [
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('배달 주소', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(
                            Provider.of<AuthProvider>(context).customerProfile?.defaultAddress ?? 
                            '주소를 설정해주세요',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                cartProvider.currentStoreName ?? '주문할 가게를 선택해주세요',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          if (cartItems.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Text('장바구니가 비어있습니다.'),
                              ),
                            )
                          else
                            ...cartItems.map((CartItem item) => Column(
                               children: [
                                 OrderItemCard(
                                   name: item.menuName,
                                   option: '기본',
                                   quantity: '수량 ${item.quantity}개',
                                   price: _formatPrice(item.totalAmount),
                                 ),
                                 if (cartItems.last != item) const Divider(),
                               ],
                             )),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                '메뉴 추가하기 +',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('리뷰 이벤트 안내', style: TextStyle(fontWeight: FontWeight.w800)),
                          SizedBox(height: 8),
                          Text(
                            '음식을 맛있게 드신 후 리뷰를 남겨주시면 기본 리워드가 즉시 지급됩니다! 작성하신 리뷰에 다른 사용자들이 좋아요를 누를 때마다 추가 리워드가 계속해서 쌓여요. 모인 리워드는 언제든 현금처럼 사용하거나 환전하실 수 있습니다.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const CommonTextField(
                      label: '가게에 전달할 요청사항',
                      hintText: '예: 덜 맵게 부탁드려요',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    OrderSummary(
                      itemsPrice: _formatPrice(itemsPrice),
                      deliveryFee: itemsPrice > 0 ? _formatPrice(deliveryFee) : '0원',
                      reward: '+${_formatPrice(expectedReward)} 예정',
                      totalPrice: _formatPrice(totalPrice),
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '결제하면 리뷰 계약 동의 여부와 주문 정보가 함께 저장됩니다.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                CommonButton(
                  label: itemsPrice > 0 ? '${_formatPrice(totalPrice)} 결제하기' : '장바구니가 비어있습니다',
                  isLoading: Provider.of<OrderProvider>(context).state.isLoading,
                  onPressed: itemsPrice > 0 ? () async {
                    final storeId = cartProvider.currentStoreId;
                    if (storeId == null) return;

                    final orderItems = cartItems.map((item) => {
                      'menuId': item.menuId,
                      'quantity': item.quantity,
                    }).toList();

                    final success = await context.read<OrderProvider>().createOrder(
                      storeId: storeId,
                      reviewContractAgreed: cartProvider.reviewContractAgreed,
                      storeRewardAmount: storeRewardAmount,
                      items: orderItems,
                    );

                    if (success) {
                      cartProvider.clearCart();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('주문이 완료되었습니다!')),
                        );
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('주문에 실패했습니다. 다시 시도해 주세요.')),
                        );
                      }
                    }
                  } : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
