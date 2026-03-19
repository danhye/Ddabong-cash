import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/section_card.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = [
      {
        'store': '바삭한 옛날통닭',
        'status': '배달완료',
        'date': '오늘 18:42',
        'price': '25,500원',
        'reward': '리뷰 가능',
      },
      {
        'store': '마라공방 강남점',
        'status': '배달중',
        'date': '어제 19:10',
        'price': '18,900원',
        'reward': '진행중',
      },
      {
        'store': '초밥한판',
        'status': '취소됨',
        'date': '03.14 12:30',
        'price': '31,200원',
        'reward': '대상 아님',
      },
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        final status = order['status']!;
        final isDelivered = status == '배달완료';

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetail),
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order['store']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    _StatusBadge(label: status),
                  ],
                ),
                const SizedBox(height: 8),
                Text(order['date']!),
                const SizedBox(height: 8),
                Text(
                  order['price']!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '리뷰 상태: ${order['reward']!}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    if (isDelivered)
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.reviewWrite),
                        child: const Text('리뷰 쓰기'),
                      ),
                  ],
                ),
              ],
            ),
          ),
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
