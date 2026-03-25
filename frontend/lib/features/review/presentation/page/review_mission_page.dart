import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/router.dart';
import 'package:flutter_application_1/app/theme.dart';
import 'package:flutter_application_1/shared/widgets/section_card.dart';

class ReviewMissionPage extends StatelessWidget {
  const ReviewMissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pending = [
      ('바삭한 옛날통닭', '오늘 18:42 주문', '작성하면 350R 적립'),
      ('마라공방 강남점', '어제 19:10 주문', '좋아요 보상 참여 가능'),
    ];
    final completed = [
      ('초밥한판', '03.11 작성완료', '온체인 기록 확인 가능'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('리뷰 미션이란?', style: TextStyle(fontWeight: FontWeight.w800)),
              SizedBox(height: 8),
              Text(
                '주문별 리뷰 계약에 동의한 건만 미션으로 보여요. 작성이 완료되면 보상이 자동 적립되고, 블록체인 기록도 확인할 수 있어요.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          '작성 대기',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...pending.map(
          (mission) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _MissionCard(
              title: mission.$1,
              subtitle: mission.$2,
              badge: mission.$3,
              buttonLabel: '리뷰 쓰기',
              onTap: () => Navigator.pushNamed(context, AppRoutes.reviewWrite),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '완료',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...completed.map(
          (mission) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _MissionCard(
              title: mission.$1,
              subtitle: mission.$2,
              badge: mission.$3,
              buttonLabel: '온체인 정보',
              onTap: () => Navigator.pushNamed(context, AppRoutes.reviewProof),
              complete: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.buttonLabel,
    required this.onTap,
    this.complete = false,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String buttonLabel;
  final VoidCallback onTap;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final color = complete ? AppColors.reward : AppColors.brand;
    final bg = complete ? AppColors.rewardSoft : AppColors.brandSoft;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  complete ? '완료' : '대기',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle),
          const SizedBox(height: 8),
          Text(
            badge,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              onPressed: onTap,
              child: Text(buttonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
