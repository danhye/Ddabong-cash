import 'package:flutter/material.dart';

import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = [
      {
        'store': '바삭한 옛날통닭',
        'status': '배달완료',
        'date': '03.21 (오늘) 18:42',
        'price': 25500,
        'event_participation': true,
        'menus': '옛날통닭 한 마리 외 1개',
        'remaining_likes': 2,
        'review_days_left': 3,
      },
      {
        'store': '마라공방 강남점',
        'status': '배달완료',
        'date': '03.15 19:10',
        'price': 18900,
        'event_participation': true,
        'menus': '마라탕 1단계 외 2개',
        'remaining_likes': 0,
        'review_days_left': 0, // 기한 만료로 리뷰버튼 숨김 처리
      },
      {
        'store': '초밥한판',
        'status': '취소됨',
        'date': '03.14 12:30',
        'price': 31200,
        'event_participation': false,
        'menus': '모둠초밥 (12P) 2개',
        'remaining_likes': 0,
      },
    ];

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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('현재 내가 보유한 좋아요', style: TextStyle(color: AppColors.brand, fontSize: 13, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('총 12개 남았습니다!', style: TextStyle(color: AppColors.brand, fontSize: 18, fontWeight: FontWeight.w800)),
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
            final status = order['status'] as String;
            final isDelivered = status == '배달완료';
            final isEvent = order['event_participation'] as bool;
            final price = order['price'] as int;
            final remainingLikes = order['remaining_likes'] as int;
            final reviewDaysLeft = order['review_days_left'] as int?;
            final bool hasLikes = remainingLikes > 0;
            final priceString = '${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원';

            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetail),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(order['date'] as String, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            _StatusBadge(label: status),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetail),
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
                          decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                          child: const Icon(Icons.storefront, color: Colors.black26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(order['store'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                              const SizedBox(height: 4),
                              Text(order['menus'] as String, style: const TextStyle(color: Colors.black54, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(priceString, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                  if (status != '취소됨') ...[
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
                          isEvent ? '리뷰 이벤트 참여' : '리뷰 이벤트 미참여',
                          style: TextStyle(
                            color: isEvent ? AppColors.brand : Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    if ((isDelivered && reviewDaysLeft != null && reviewDaysLeft > 0) || hasLikes) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (isDelivered && reviewDaysLeft != null && reviewDaysLeft > 0)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewWrite),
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
                          if ((isDelivered && reviewDaysLeft != null && reviewDaysLeft > 0) && hasLikes)
                            const SizedBox(width: 8),
                          if (hasLikes)
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewList),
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
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final bool done = label == '배달완료';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: done ? AppColors.rewardSoft : AppColors.brandSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: done ? AppColors.reward : AppColors.brand,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
