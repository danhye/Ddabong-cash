import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_page_shell.dart';
import '../../../../shared/widgets/section_card.dart';
import '../provider/review_provider.dart';

class ReviewProofPage extends StatefulWidget {
  const ReviewProofPage({super.key});

  @override
  State<ReviewProofPage> createState() => _ReviewProofPageState();
}

class _ReviewProofPageState extends State<ReviewProofPage> {
  int? _reviewId;
  bool _isFirstLoad = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstLoad) {
      final args = ModalRoute.of(context)?.settings.arguments;
      int? reviewId;
      if (args is Map<String, dynamic>) {
        reviewId = args['reviewId'] as int?;
      } else if (args is int) {
        reviewId = args;
      }

      if (reviewId != null) {
        _reviewId = reviewId;
        Future.microtask(() {
          if (mounted) {
            context.read<ReviewProvider>().fetchOnchainInfo(reviewId!);
          }
        });
      }
      _isFirstLoad = false;
    }
}

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      title: '리뷰 계약 증빙',
      child: Consumer<ReviewProvider>(
        builder: (context, reviewProvider, child) {
          final state = reviewProvider.state;
          final onchain = state.onchainInfo;

          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && onchain == null) {
            return Center(child: Text(state.errorMessage!));
          }

          // Case where record exists but txHash is null
          final isPending = onchain != null && onchain.txHash == null;
          final isNotFound = onchain == null || (onchain.txHash == null && onchain.recordedAt == null);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('계약 상태', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          !isNotFound && !isPending ? Icons.verified_rounded : Icons.pending_rounded,
                          color: !isNotFound && !isPending ? AppColors.reward : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(isNotFound ? '리뷰 기록 없음' : (isPending ? '온체인 기록 중...' : '완료 및 온체인 반영')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('온체인 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    _InfoRow(label: '계약 참조 번호', value: _reviewId != null ? '#ORD-$_reviewId' : '-'),
                    _InfoRow(label: '트랜잭션 해시', value: onchain?.txHash ?? '기록 대기 중'),
                    _InfoRow(label: '컨트랙트 주소', value: onchain?.contractAddress ?? '-'),
                    _InfoRow(
                      label: '블록 기록 시각',
                      value: onchain?.recordedAt != null 
                          ? DateFormat('yyyy-MM-dd HH:mm:ss').format(onchain!.recordedAt) 
                          : '-',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('리워드 적립 정보', style: TextStyle(fontWeight: FontWeight.w800)),
                    SizedBox(height: 12),
                    _InfoRow(label: '적립 수량', value: '지정 보상액'),
                    _InfoRow(label: '보관 방식', value: '서버 관리 지갑'),
                    _InfoRow(label: '사용자 액션', value: '리워드 내역/환전만 관리'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
