import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';
import '../widget/order_item_card.dart';
import '../widget/order_summary.dart';

class OrderCreatePage extends StatelessWidget {
  const OrderCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('주문서')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              children: const [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('배달 주소', style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 8),
                      Text('서울시 강남구 테헤란로 152, 101동 1203호'),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                SectionCard(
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
                SizedBox(height: 16),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('리뷰 이벤트 안내', style: TextStyle(fontWeight: FontWeight.w800)),
                      SizedBox(height: 8),
                      Text(
                        '이 주문은 리뷰 계약 대상입니다. 주문 완료 후 배달이 끝나면 리뷰 미션이 생성되고, 리뷰 작성 완료 시 서버 지갑으로 리워드가 적립됩니다.',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                CommonTextField(
                  label: '가게에 전달할 요청사항',
                  hintText: '예: 덜 맵게 부탁드려요',
                  maxLines: 3,
                ),
                SizedBox(height: 16),
                OrderSummary(
                  itemsPrice: '23,500원',
                  deliveryFee: '2,000원',
                  reward: '+350R 예정',
                  totalPrice: '25,500원',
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
              label: '25,500원 결제하기',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
