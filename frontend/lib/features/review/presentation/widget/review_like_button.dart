import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

class ReviewLikeButton extends StatefulWidget {
  const ReviewLikeButton({super.key, this.initialCount = 12});

  final int initialCount;

  @override
  State<ReviewLikeButton> createState() => _ReviewLikeButtonState();
}

class _ReviewLikeButtonState extends State<ReviewLikeButton> {
  late int count = widget.initialCount;
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () {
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
              content: const Text('좋아요 보유 시 좋아요가 차감되며, 좋아요는 취소할 수 없습니다.\n\n해당 리뷰에 좋아요를 누르시겠습니까?'),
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
        ).then((confirmed) {
          if (confirmed == true) {
            setState(() {
              selected = true;
              count += 1;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('좋아요가 반영되었습니다!')),
            );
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
