import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import 'review_like_button.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.nickname,
    required this.date,
    required this.content,
    required this.rewardLabel,
  });

  final String nickname;
  final String date;
  final String content;
  final String rewardLabel;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person_outline)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nickname, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(date, style: const TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.rewardSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    rewardLabel,
                    style: const TextStyle(
                      color: AppColors.reward,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('⭐ 5.0'),
            const SizedBox(height: 8),
            Text(content),
            const SizedBox(height: 14),
            const Row(
              children: [
                ReviewLikeButton(),
                Spacer(),
                Text(
                  '좋아요 보상 지급 가능',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
