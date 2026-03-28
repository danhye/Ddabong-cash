import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';
import 'package:provider/provider.dart';
import '../provider/review_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:intl/intl.dart';

class ReviewWritePage extends StatefulWidget {
  const ReviewWritePage({super.key});

  @override
  State<ReviewWritePage> createState() => _ReviewWritePageState();
}

class _ReviewWritePageState extends State<ReviewWritePage> {
  int _rating = 5;
  final TextEditingController _contentController = TextEditingController();

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    return DateFormat('MM.dd HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final orderId = args['orderId'] as int;
    final storeName = args['storeName'] as String;
    final createdAt = args['createdAt'] as DateTime;
    final rewardAmount = args['rewardAmount'] as int;

    return AppPageShell(
      title: '리뷰 작성',
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Consumer<ReviewProvider>(
          builder: (context, reviewProvider, child) {
            return CommonButton(
              label: reviewProvider.state.isLoading ? '처리 중...' : '리뷰 작성 완료',
              onPressed: reviewProvider.state.isLoading 
                ? null 
                : () async {
                    if (_contentController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('리뷰 내용을 입력해주세요.')),
                      );
                      return;
                    }
                    final success = await reviewProvider.submitReview(
                      orderId: orderId,
                      content: _contentController.text.trim(),
                      rating: _rating,
                    );
                    if (success) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('리뷰가 성공적으로 등록 되었습니다!')),
                        );
                        // 주문 내역 새로고침 (리뷰 작성 버튼 숨기기 위함)
                        context.read<OrderProvider>().fetchMyOrders();
                        Navigator.pushReplacementNamed(context, AppRoutes.reviewProof);
                      }
                    } else {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('리뷰 등록에 실패했습니다. 다시 시도해 주세요.')),
                        );
                      }
                    }
                  },
            );
          },
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('리뷰 미션 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('주문: $storeName · ${_formatDateTime(createdAt)}'),
                const SizedBox(height: 6),
                if (args['reviewContractAgreed'] == true)
                  Text('작성 완료 시 +${rewardAmount}R 적립 예정')
                else
                  const Text('리뷰 이벤트 미참여 (리워드 적립 대상 제외)', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '별점',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _rating = index + 1;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    index < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.amber,
                    size: 38,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('사진 첨부', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('갤러리에서 리뷰 사진을 선택합니다.')),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 28, color: Colors.black54),
                          SizedBox(height: 8),
                          Text('사진 선택 영역', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CommonTextField(
            label: '리뷰 내용',
            hintText: '맛, 양, 배달상태를 자유롭게 남겨주세요',
            maxLines: 6,
            controller: _contentController,
          ),
        ],
      ),
    );
  }
}
