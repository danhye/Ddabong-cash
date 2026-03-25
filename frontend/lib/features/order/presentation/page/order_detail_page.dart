import 'package:flutter/material.dart';

import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_item_card.dart';
import 'package:flutter_application_1/features/order/presentation/widget/order_summary.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '주문 상세',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('주문 상태', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 10),
                Text('배달완료 · 오늘 18:42'),
                SizedBox(height: 6),
                Text('리뷰 계약 생성됨 / 리뷰 작성 가능'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('주문 메뉴', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                OrderItemCard(
                  name: '옛날통닭 한 마리',
                  option: '뼈 / 매운양념 추가',
                  quantity: '수량 1개',
                  price: '18,000원',
                ),
                Divider(),
                OrderItemCard(
                  name: '치즈볼 5개',
                  option: '기본',
                  quantity: '수량 1개',
                  price: '5,500원',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const OrderSummary(
            itemsPrice: '23,500원',
            deliveryFee: '2,000원',
            reward: '+350R 예정',
            totalPrice: '25,500원',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewWrite),
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('리뷰 작성하기'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewProof),
            icon: const Icon(Icons.verified_outlined),
            label: const Text('리뷰 계약 온체인 정보 보기'),
          ),
        ],
      ),
    );
  }
}
