import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/full_page_image_viewer.dart';
import 'review_like_button.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    this.nickname = '사용자',
    required this.date,
    required this.content,
    required this.rewardLabel,
    this.images = const [],
    required this.orderedMenu,
    this.likeRewardStatus = '좋아요 보상 지급 가능',
    this.reviewId,
    this.orderId,
    this.isLiked = false,
    this.initialLikeCount = 0,
    this.onTap,
  });

  final String nickname;
  final String date;
  final String content;
  final String rewardLabel;
  final List<String> images;
  final Widget orderedMenu;
  final String likeRewardStatus;
  final int? reviewId;
  final int? orderId;
  final bool isLiked;
  final int initialLikeCount;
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
                  // Hidden reward label as it's now used for rating below
                  /*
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
                  */
                ],
              ),
              const SizedBox(height: 12),
              Text(rewardLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (images.isNotEmpty) ...[
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FullPageImageViewer(
                                images: images,
                                initialIndex: index,
                              ),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            images[index],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              width: 100,
                              height: 100,
                              color: Colors.grey[200],
                              child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                            ),
                          ),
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
                  ReviewLikeButton(
                    reviewId: reviewId, 
                    orderId: orderId,
                    isLiked: isLiked,
                    initialCount: initialLikeCount,
                  ),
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
