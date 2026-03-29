import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

import 'package:provider/provider.dart';
import '../provider/review_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';
import 'package:flutter_application_1/features/reward/presentation/provider/reward_provider.dart';

class ReviewLikeButton extends StatefulWidget {
  const ReviewLikeButton({
    super.key, 
    this.initialCount = 0,
    this.isLiked = false,
    this.reviewId,
    this.orderId,
  });

  final int initialCount;
  final bool isLiked;
  final int? reviewId;
  final int? orderId;

  @override
  State<ReviewLikeButton> createState() => _ReviewLikeButtonState();
}

class _ReviewLikeButtonState extends State<ReviewLikeButton> {
  late bool selected = widget.isLiked;
  late int localCount;

  @override
  void initState() {
    super.initState();
    localCount = widget.initialCount;
  }

  @override
  void didUpdateWidget(ReviewLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLiked != widget.isLiked) {
      selected = widget.isLiked;
    }
    if (oldWidget.initialCount != widget.initialCount) {
      localCount = widget.initialCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    // If orderId is null, it means the user came here without an active order to use for liking.
    final bool hasContext = widget.orderId != null && widget.reviewId != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        debugPrint('LikeButton: onTap fired. reviewId: ${widget.reviewId}, orderId: ${widget.orderId}');
        
        if (!hasContext) {
          debugPrint('LikeButton: Early return due to missing context');
          return;
        }

        if (selected) {
          debugPrint('LikeButton: Early return due to already selected');
          return;
        }

        final reviewProvider = context.read<ReviewProvider>();
        final orderProvider = context.read<OrderProvider>();
        final rewardProvider = context.read<RewardProvider>();

        debugPrint('LikeButton: Opening confirmation dialog');
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('리뷰 좋아요', style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text('보유한 좋아요가 1개 차감되며, 취소할 수 없습니다.\n\n해당 리뷰에 좋아요를 누르시겠습니까?'),
              actions: [
                TextButton(
                  onPressed: () {
                    debugPrint('LikeButton: Dialog Cancel pressed');
                    Navigator.pop(context, false);
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () {
                    debugPrint('LikeButton: Dialog Confirm pressed');
                    Navigator.pop(context, true);
                  },
                  style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                  child: const Text('확인', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ).then((confirmed) async {
          debugPrint('LikeButton: Dialog result: $confirmed');
          if (!mounted) return;
          if (confirmed == true) {
            debugPrint('LikeButton: Calling likeReview API...');
            final result = await reviewProvider.likeReview(
              widget.reviewId!, 
              widget.orderId!,
            );
            debugPrint('LikeButton: API Result: $result');

            if (!mounted) return;

            if (result['success'] == true) {
              setState(() {
                selected = true;
                localCount += 1; // Increment the shown count
              });
              
              debugPrint('LikeButton: Refreshing providers...');
              // Await state refreshes
              await orderProvider.fetchMyOrders();
              await orderProvider.fetchOrderDetail(widget.orderId!);
              await rewardProvider.fetchRewardHistory();
              
              if (!mounted) return;
            } else {
              debugPrint('LikeButton: Showing error dialog for code: ${result['code']}');
              String errorMessage = result['message'] ?? '알 수 없는 오류가 발생했습니다.';
              if (result['code'] == 'REVIEW_NOT_FOUND' || result['code'] == 'CONTRACT_NOT_FOUND') {
                errorMessage = '리뷰를 먼저 작성해주세요!';
              } else if (result['code'] == 'SELF_LIKE_NOT_ALLOWED') {
                errorMessage = '본인의 리뷰에는 좋아요를 누를 수 없습니다.';
              } else if (result['code'] == 'LIKE_QUOTA_EXCEEDED') {
                errorMessage = '사용 가능한 좋아요 할당량을 모두 소진하셨습니다.';
              } else if (result['code'] == 'LIKE_PERIOD_EXPIRED') {
                errorMessage = '좋아요 가능 기간(배달 완료 후 3일)이 만료되었습니다.';
              } else if (result['code'] == 'DUPLICATE_LIKE') {
                errorMessage = '이미 좋아요를 누른 리뷰입니다.';
              } else if (result['code'] == 'NOT_AGREED') {
                errorMessage = '리뷰 이벤트에 동의한 주문이 필요합니다.';
              }

              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('좋아요 안내', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    content: Text(errorMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                        child: const Text('확인', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  );
                },
              );
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF2F1) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? AppColors.danger.withOpacity(0.3) : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 16,
              color: selected ? AppColors.danger : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              '$localCount',
              style: TextStyle(
                color: selected ? AppColors.danger : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
