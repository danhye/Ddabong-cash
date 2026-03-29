import 'package:flutter/material.dart';

import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_item_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_summary.dart';

import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:provider/provider.dart';
import '../../data/model/order_model.dart';
import 'package:intl/intl.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderId = ModalRoute.of(context)!.settings.arguments as int;
      context.read<OrderProvider>().fetchOrderDetail(orderId);
    });
  }

  String _formatDate(DateTime date) {
    return DateFormat('MM.dd HH:mm').format(date);
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'CREATED':
        return '주문 진행중';
      case 'CONFIRMED':
        return '배달중';
      case 'DELIVERED':
        return '배달완료';
      case 'CANCELLED':
        return '주문 취소';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final state = orderProvider.state;
        final order = state.orderDetail;

        if (state.isLoading || order == null) {
          return const AppPageShell(
            title: '주문 상세',
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final statusLabel = _getStatusLabel(order.orderStatus);
        final isDelivered = order.orderStatus == 'DELIVERED';
        final isEvent = order.reviewContractAgreed;
        final remainingLikes = order.likeQuota;
        final bool hasLikes = remainingLikes > 0;

        // Calculate review days left (Same logic as history page)
        final now = DateTime.now();
        final referenceDate = order.deliveredAt ?? order.createdAt;
        final today = DateTime(now.year, now.month, now.day);
        final deliveredDate = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
        final int diffDays = today.difference(deliveredDate).inDays;
        final int reviewDaysLeft = (3 - diffDays).clamp(1, 3).toInt();
        final bool isWithinReviewPeriod = isDelivered && diffDays >= 0 && diffDays <= 2;

        print('DEBUG: [OrderDetailPage] OrderId: ${order.orderId}, Store: ${order.storeName}\n'
              '   - Status: ${order.orderStatus}, isDeliveredBadge: $isDelivered, isEvent: $isEvent\n'
              '   - remainingLikes: $remainingLikes, hasLikes: $hasLikes\n'
              '   - isReviewed: ${order.isReviewed}, Agreed: ${order.reviewContractAgreed}\n'
              '   - diffDays: $diffDays, isWithinReviewPeriod: $isWithinReviewPeriod\n'
              '   - referenceDate: $referenceDate, today: $today');

        return AppPageShell(
          title: '주문 상세',
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('주문 상태', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: order.storeImage != null
                                ? Image.network(
                                    order.storeImage!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.storefront, color: Colors.black26, size: 24),
                                  )
                                : const Icon(Icons.storefront, color: Colors.black26, size: 24),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order.storeName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('$statusLabel · ${_formatDate(order.deliveredAt ?? order.createdAt)}', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          isEvent ? '리뷰 이벤트 참여중' : '리뷰 이벤트 미참여',
                          style: TextStyle(
                            color: isEvent ? AppColors.brand : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isWithinReviewPeriod && (!order.isReviewed || hasLikes)) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: hasLikes ? Colors.pink[50] : Colors.grey[200],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              hasLikes ? '남은 좋아요 $remainingLikes개' : '좋아요 소진완료',
                              style: TextStyle(
                                color: hasLikes ? Colors.pink[400] : Colors.grey[600],
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('주문 메뉴', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    ...order.orderItems.map((item) => OrderItemCard(
                          name: item.menuName,
                          option: '기본',
                          quantity: '수량 ${item.quantity}개',
                          price: '${NumberFormat('#,###').format(item.price)}원',
                          imageUrl: item.menuImage,
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OrderSummary(
                itemsPrice: '${NumberFormat('#,###').format(order.orderAmount)}원',
                deliveryFee: '0원', // Mock delivery fee or add to model if needed
                totalPrice: '${NumberFormat('#,###').format(order.orderAmount)}원',
              ),
              if (isWithinReviewPeriod && (!order.isReviewed || (hasLikes && order.reviewContractAgreed))) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (!order.isReviewed)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pushNamed(
                            context, 
                            AppRoutes.reviewWrite, 
                            arguments: {
                              'orderId': order.orderId,
                              'storeName': order.storeName,
                              'createdAt': order.createdAt,
                              'rewardAmount': order.rewardPool,
                              'reviewContractAgreed': order.reviewContractAgreed,
                            },
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.brand),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('리뷰 쓰기', style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.brandSoft,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '$reviewDaysLeft일 남음',
                                  style: const TextStyle(color: AppColors.brand, fontSize: 10, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!order.isReviewed && (hasLikes && order.reviewContractAgreed))
                      const SizedBox(width: 8),
                    if (!order.isReviewed || (hasLikes && order.reviewContractAgreed))
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewList, arguments: {
                            'storeId': order!.storeId,
                            'orderId': order.orderId,
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandSoft,
                            foregroundColor: AppColors.brand,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('좋아요 하러가기', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewProof, arguments: order.orderId),
                icon: const Icon(Icons.verified_outlined),
                label: const Text('리뷰 계약 온체인 정보 보기'),
              ),
            ],
          ),
        );
      },
    );
  }
}
