import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';

class ReviewWritePage extends StatefulWidget {
  const ReviewWritePage({super.key});

  @override
  State<ReviewWritePage> createState() => _ReviewWritePageState();
}

class _ReviewWritePageState extends State<ReviewWritePage> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '리뷰 작성',
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: CommonButton(
          label: '리뷰 작성 완료 처리',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.reviewProof),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('리뷰 미션 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('주문: 바삭한 옛날통닭 · 오늘 18:42'),
                SizedBox(height: 6),
                Text('작성 완료 시 +350R 적립 예정'),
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
          const CommonTextField(
            label: '리뷰 내용',
            hintText: '맛, 양, 배달상태를 자유롭게 남겨주세요',
            maxLines: 6,
          ),
        ],
      ),
    );
  }
}
