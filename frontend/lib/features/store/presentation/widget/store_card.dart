import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/core/config/env.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';

class StoreCard extends StatelessWidget {
  const StoreCard({
    super.key,
    required this.name,
    required this.rating,
    required this.eta,
    required this.fee,
    required this.rewardLabel,
    this.imageUrl,
    this.onTap,
  });

  final String name;
  final String rating;
  final String eta;
  final String fee;
  final String rewardLabel;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: imageUrl != null && imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          imageUrl!.startsWith('https://')
                              ? imageUrl!
                              : imageUrl!.startsWith('http://')
                                  ? imageUrl!.replaceFirst('http://', 'https://')
                                  : 'https://j14a108.p.ssafy.io$imageUrl',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.restaurant_rounded, size: 32),
                        ),
                      )
                    : const Icon(Icons.restaurant_rounded, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text('⭐ $rating · $eta'),
                    const SizedBox(height: 4),
                    Text(
                      fee,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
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
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}