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
    this.imageCount = 0,
    required this.orderedMenu,
    this.likeRewardStatus = '좋아요 보상 지급 가능',
    this.onTap,
  });

  final String nickname;
  final String date;
  final String content;
  final String rewardLabel;
  final int imageCount;
  final Widget orderedMenu;
  final String likeRewardStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.black.withOpacity(0.1),
        highlightColor: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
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
              const SizedBox(height: 12),
              if (imageCount > 0) ...[
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: imageCount,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Center(
                          child: Icon(Icons.image_outlined, color: Colors.grey[400]),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(content),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: orderedMenu,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const ReviewLikeButton(),
                  const Spacer(),
                  Text(
                    likeRewardStatus,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
