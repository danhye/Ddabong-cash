import 'package:flutter/material.dart';
import 'package:flutter_application_1/shared/widgets/app_page_shell.dart';
import 'package:flutter_application_1/features/review/presentation/widget/review_card.dart';

class ReviewListPage extends StatelessWidget {
  const ReviewListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '리뷰',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(selected: true, onSelected: _noop, label: Text('전체')),
              FilterChip(selected: false, onSelected: _noop, label: Text('사진 리뷰')),
              FilterChip(selected: false, onSelected: _noop, label: Text('보상 높은순')),
            ],
          ),
          SizedBox(height: 16),
          ReviewCard(
            nickname: '푸드덕후',
            date: '오늘',
            content: '바삭하고 따뜻하게 와서 만족했어요. 소스도 넉넉하고 배달도 빨랐습니다.',
            rewardLabel: '작성 보상 +350R',
            imageCount: 3,
            orderedMenu: '양념 반 / 후라이드 반 외 1개',
          ),
          SizedBox(height: 12),
          ReviewCard(
            nickname: '매운맛좋아',
            date: '어제',
            content: '양념이 진하고 맛있어요. 다음에는 순살도 먹어볼게요.',
            rewardLabel: '좋아요 보상 가능',
            imageCount: 2,
            orderedMenu: '순살 양념치킨 1개',
          ),
          SizedBox(height: 12),
          ReviewCard(
            nickname: '단골손님',
            date: '3일 전',
            content: '언제나 변함없이 맛있습니다. 치즈볼은 필수 추가에요!',
            rewardLabel: '보상 종료',
            imageCount: 0,
            orderedMenu: '치즈볼 5개 외 1개',
            likeRewardStatus: '좋아요 보상 지급 마감',
          ),
        ],
      ),
    );
  }
}

void _noop(bool _) {}
