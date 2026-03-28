import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

import 'package:provider/provider.dart';
import '../provider/review_provider.dart';
import 'package:flutter_application_1/features/order/presentation/provider/order_provider.dart';

class ReviewLikeButton extends StatefulWidget {
  const ReviewLikeButton({
    super.key, 
    this.initialCount = 0,
    this.reviewId,
    this.orderId,
  });

  final int initialCount;
  final int? reviewId;
  final int? orderId;

  @override
  State<ReviewLikeButton> createState() => _ReviewLikeButtonState();
}

class _ReviewLikeButtonState extends State<ReviewLikeButton> {
  late int count = widget.initialCount;
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    // If orderId is null, it means the user came here without an active order to use for liking.
    final bool canLike = widget.orderId != null && widget.reviewId != null;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: !canLike ? () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('주문 내역에서 "좋아요 하러가기"를 통해 들어오셔야 좋아요를 누를 수 있습니다.')),
        );
      } : () {
        if (selected) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('이미 누른 좋아요는 취소할 수 없습니다.')),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('리뷰 좋아요', style: TextStyle(fontWeight: FontWeight.bold)),
              content: const Text('보유한 좋아요가 1개 차감되며, 취소할 수 없습니다.\n\n해당 리뷰에 좋아요를 누르시겠습니까?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: TextButton.styleFrom(foregroundColor: AppColors.brand),
                  child: const Text('확인', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ).then((confirmed) async {
          if (confirmed == true) {
            final result = await context.read<ReviewProvider>().likeReview(
              widget.reviewId!, 
              widget.orderId!,
            );

            if (result['success'] == true) {
              setState(() {
                selected = true;
                count += 1;
              });
              // Update global likes count in OrderProvider
              context.read<OrderProvider>().fetchMyOrders();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('좋아요가 반영되었습니다!')),
              );
            } else {
              // Show premium alert dialog for errors
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 8),
                        Text('좋아요 실패', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    content: Text(result['message'] ?? '알 수 없는 오류가 발생했습니다.'),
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
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.rewardSoft : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 16,
              color: selected ? AppColors.reward : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                color: selected ? AppColors.reward : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
