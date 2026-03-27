import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/ai_analysis_provider.dart';
import '../../../../app/theme.dart';

class AiReviewInsightCard extends StatefulWidget {
  final int storeId;

  const AiReviewInsightCard({
    super.key,
    required this.storeId,
  });

  @override
  State<AiReviewInsightCard> createState() => _AiReviewInsightCardState();
}

class _AiReviewInsightCardState extends State<AiReviewInsightCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('AiReviewInsightCard: initState calling fetchAnalysis for ${widget.storeId}');
      context.read<AiAnalysisProvider>().fetchAnalysis(widget.storeId);
    });
  }

  // Trigger fetch again if storeId changes (though unlikely for this page)
  @override
  void didUpdateWidget(AiReviewInsightCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storeId != widget.storeId) {
      print('AiReviewInsightCard: didUpdateWidget calling fetchAnalysis for ${widget.storeId}');
      context.read<AiAnalysisProvider>().fetchAnalysis(widget.storeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AiAnalysisProvider>(
      builder: (context, aiProvider, child) {
        final aiState = aiProvider.state;

        if (aiState.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (aiState.analysis == null || (aiState.analysis!.overallSummary.isEmpty && aiState.analysis!.topPositiveTags.isEmpty)) {
          if (aiState.errorMessage != null) {
            final bool isInsufficientReviews = aiState.errorMessage == '분석할 리뷰가 부족합니다';
            
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isInsufficientReviews ? Colors.grey[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: isInsufficientReviews ? Colors.black12 : Colors.red.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    isInsufficientReviews ? Icons.info_outline : Icons.error_outline,
                    color: isInsufficientReviews ? Colors.grey : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isInsufficientReviews ? '분석할 리뷰가 부족합니다' : 'AI 분석 로드 실패',
                          style: TextStyle(
                            color: isInsufficientReviews ? Colors.grey : Colors.red,
                            fontWeight: isInsufficientReviews ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        if (!isInsufficientReviews) ...[
                          const SizedBox(height: 4),
                          Text(
                            aiState.errorMessage!,
                            style: TextStyle(color: Colors.red[700], fontSize: 13),
                          ),
                          TextButton(
                            onPressed: () => aiProvider.fetchAnalysis(widget.storeId),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            child: const Text('다시 시도'),
                          )
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          
          if (aiState.analysis != null && aiState.analysis!.overallSummary.isEmpty && !aiState.isLoading) {
             // Analysis was received but it's empty
             return Container(
               width: double.infinity,
               padding: const EdgeInsets.all(20),
               decoration: BoxDecoration(
                 color: Colors.grey[50],
                 borderRadius: BorderRadius.circular(24),
                 border: Border.all(color: Colors.black12),
               ),
               child: const Row(
                 children: [
                   Icon(Icons.info_outline, color: Colors.grey),
                   SizedBox(width: 8),
                   Expanded(
                     child: Text(
                       '분석할 리뷰가 부족합니다',
                       style: TextStyle(color: Colors.grey),
                     ),
                   ),
                 ],
               ),
             );
          }

          return const SizedBox.shrink();
        }

        final analysis = aiState.analysis!;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.brandSoft.withOpacity(0.6),
                AppColors.brandSoft.withOpacity(0.2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF1A237E).withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A237E).withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF1A237E), Colors.blue],
                    ).createShader(bounds),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'AI 리뷰 인사이트',
                    style: TextStyle(
                      color: Color(0xFF1A237E),
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...analysis.topPositiveTags.take(4).map((tag) => _AiKeywordChip(label: tag.name, isPositive: true)),
                  ...analysis.situationTags.take(2).map((tag) => _AiKeywordChip(label: tag, isPositive: false)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '✨ 최근 리뷰를 분석해봤어요!\n"${analysis.overallSummary}"',
                style: const TextStyle(
                  color: Colors.black87,
                  height: 1.5,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AiKeywordChip extends StatelessWidget {
  final String label;
  final bool isPositive;

  const _AiKeywordChip({
    required this.label,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPositive ? const Color(0xFFE8EAF6) : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPositive ? const Color(0xFF1A237E).withOpacity(0.1) : Colors.black12,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isPositive ? const Color(0xFF1A237E) : Colors.black54,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
