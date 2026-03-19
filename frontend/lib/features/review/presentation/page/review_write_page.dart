import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/common_button.dart';
import '../../../../shared/widgets/common_text_field.dart';
import '../../../../shared/widgets/section_card.dart';

class ReviewWritePage extends StatelessWidget {
  const ReviewWritePage({super.key});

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
          const Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber, size: 34),
              Icon(Icons.star_rounded, color: Colors.amber, size: 34),
              Icon(Icons.star_rounded, color: Colors.amber, size: 34),
              Icon(Icons.star_rounded, color: Colors.amber, size: 34),
              Icon(Icons.star_half_rounded, color: Colors.amber, size: 34),
            ],
          ),
          const SizedBox(height: 20),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TagChip(label: '양 많아요'),
              _TagChip(label: '배달 빨라요'),
              _TagChip(label: '다시 주문할래요'),
              _TagChip(label: '포장 깔끔해요'),
            ],
          ),
          const SizedBox(height: 20),
          const CommonTextField(
            label: '리뷰 내용',
            hintText: '맛, 양, 배달상태를 자유롭게 남겨주세요',
            maxLines: 6,
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('사진 첨부', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Container(
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: Text('사진 업로드 영역'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionCard(
            child: Text(
              '작성 완료 처리 시 review-contracts/{id}/complete API를 호출하고, 이후 온체인 정보 조회 화면으로 연결하는 UX를 추천합니다.',
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: false,
      onSelected: (_) {},
      label: Text(label),
    );
  }
}
