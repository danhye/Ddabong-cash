import 'package:flutter/material.dart';

import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';

import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:flutter_application_1/features/order/data/model/order_model.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchMyOrders();
    });
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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
        final orders = state.orders;

        if (state.isLoading && orders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (orders.isEmpty) {
          return const Center(child: Text('주문 내역이 없습니다.'));
        }

        // Global total remaining likes from state
        final totalLikes = state.totalLikes;
        print('DEBUG: [OrderHistoryPage] Total Remaining Likes (Header): $totalLikes');

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // 상단 보유 좋아요 배너
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: AppColors.brand, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('현재 내가 보유한 좋아요', style: TextStyle(color: AppColors.brand, fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('총 $totalLikes개 남았습니다!', style: const TextStyle(color: AppColors.brand, fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('1만원당 1개 지급', style: TextStyle(color: AppColors.brand, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                final statusLabel = _getStatusLabel(order.orderStatus);
                final isDelivered = order.orderStatus == 'DELIVERED';
                final isEvent = order.reviewContractAgreed;
                final price = order.orderAmount;
                final remainingLikes = order.likeQuota;
                final bool hasLikes = remainingLikes > 0;
                final priceString = '${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원';

                // Calculate review days left (3 calendar days after delivery or creation)
                final now = DateTime.now();
                final referenceDate = order.deliveredAt ?? order.createdAt;
                final today = DateTime(now.year, now.month, now.day);
                final deliveredDate = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
                final int elapsedDays = today.difference(deliveredDate).inDays;
                final int diffDays = elapsedDays; // alias for legacy logs
                final int remainingDays = (3 - elapsedDays).clamp(0, 3);
                final int reviewDaysLeft = remainingDays;
                final bool isWithinReviewPeriod = remainingDays > 0;

                print('DEBUG: [OrderHistoryPage] OrderId: ${order.orderId}, Store: ${order.storeName}\n'
                      '   - Status: ${order.orderStatus}, isDeliveredBadge: $isDelivered, isEvent: $isEvent\n'
                      '   - remainingLikes: $remainingLikes, hasLikes: $hasLikes\n'
                      '   - isReviewed: ${order.isReviewed}, Agreed: ${order.reviewContractAgreed}\n'
                      '   - diffDays: $diffDays, isWithinReviewPeriod: $isWithinReviewPeriod\n'
                      '   - referenceDate: $referenceDate, today: $today');

                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetail, arguments: order.orderId),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDate(order.createdAt), style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                _StatusBadge(label: statusLabel),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetail, arguments: order.orderId),
                                  child: const Text('주문상세 >', style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 24, thickness: 1, color: Color(0xFFEEEEEE)),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 60, height: 60,
                              decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border)
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: order.storeImage != null
                                ? Image.network(
                                    order.storeImage!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.storefront, color: Colors.black26),
                                  )
                                : const Icon(Icons.storefront, color: Colors.black26),
                            ),
                          ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(order.storeName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                                  const SizedBox(height: 4),
                                  const Text('주문 상세 보기', style: TextStyle(color: Colors.black54, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(priceString, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                      if (order.orderStatus == 'DELIVERED' && isWithinReviewPeriod && (!order.isReviewed || hasLikes)) ...[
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
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              isEvent ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              color: isEvent ? AppColors.brand : Colors.grey,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isEvent ? '리뷰이벤트 참여' : '리뷰이벤트 미참여',
                              style: TextStyle(
                                color: isEvent ? AppColors.brand : Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        if (isDelivered && isWithinReviewPeriod && (!order.isReviewed || (hasLikes && order.reviewContractAgreed))) ...[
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
                                  onPressed: () {
                                    if (!order.isReviewed) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Row(
                                            children: [
                                              Icon(Icons.error_outline, color: Colors.orange),
                                              SizedBox(width: 8),
                                              Text('안내', style: TextStyle(fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                          content: const Text('다른 사람의 리뷰에 좋아요를 누르려면\n먼저 본인의 리뷰를 작성해야 합니다.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context),
                                              style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                                              child: const Text('확인', style: TextStyle(fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                        ),
                                      );
                                      return;
                                    }
                                    print('Navigating from History to ReviewList with storeId: ${order.storeId}, orderId: ${order.orderId}');
                                    Navigator.pushNamed(context, AppRoutes.reviewList, arguments: {
                                      'storeId': order.storeId,
                                      'orderId': order.orderId,
                                    });
                                  },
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
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (label) {
      case '주문 진행중':
        bgColor = AppColors.brandSoft;
        textColor = AppColors.brand;
        break;
      case '배달중':
        bgColor = Colors.blue[50]!;
        textColor = Colors.blue[600]!;
        break;
      case '배달완료':
        bgColor = AppColors.rewardSoft;
        textColor = AppColors.reward;
        break;
      case '주문 취소':
        bgColor = Colors.grey[200]!;
        textColor = Colors.grey[600]!;
        break;
      default:
        bgColor = AppColors.brandSoft;
        textColor = AppColors.brand;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
