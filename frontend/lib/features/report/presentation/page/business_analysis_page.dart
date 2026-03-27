import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/features/store/presentation/provider/store_provider.dart';
import 'package:flutter_application_1/features/report/data/model/analysis_model.dart';
import 'package:flutter_application_1/app/theme.dart';

class BusinessAnalysisPage extends StatefulWidget {
  final int storeId;
  final String storeName;

  const BusinessAnalysisPage({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<BusinessAnalysisPage> createState() => _BusinessAnalysisPageState();
}

class _BusinessAnalysisPageState extends State<BusinessAnalysisPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().fetchOwnerAnalysis(widget.storeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.storeName} 분석'),
        centerTitle: true,
      ),
      body: Consumer<StoreProvider>(
        builder: (context, provider, child) {
          if (provider.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final report = provider.state.analysisReport;
          if (report == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics_outlined, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('분석 데이터를 불러올 수 없습니다.'),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCard(context, report),
                const SizedBox(height: 24),
                _buildBalanceChart(context, report.balanceData),
                const SizedBox(height: 24),
                _buildInsightCard(context, report.aiInsight),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, OwnerAnalysisResponse report) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'AI 리뷰 요약 리포트',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '총 ${report.totalReviews}개의 소비자 리뷰가\n분석되었습니다',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '현재 분석 모드: ${report.analysisMode}',
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceChart(BuildContext context, BalanceData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            '항목별 상세 점수',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: List.generate(data.radarLabels.length, (index) {
              final label = data.radarLabels[index];
              final score = data.radarScores[index];
              final count = data.mentionCounts[index];
              
              return Padding(
                padding: EdgeInsets.only(bottom: index == data.radarLabels.length - 1 ? 0 : 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '$score점 / ${count}회 언급',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.brand),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Stack(
                      children: [
                        Container(
                          height: 10,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.border.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: score / 100,
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getScoreColor(score),
                                  _getScoreColor(score).withOpacity(0.7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context, AiInsight insight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            '비즈니스 인사이트',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInsightSection(
                context,
                icon: Icons.tips_and_updates_outlined,
                title: 'AI 총평',
                content: insight.summaryText,
                color: AppColors.brand,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(),
              ),
              _buildInsightList(
                context,
                title: '칭찬 받은 항목 👍',
                items: insight.improvementPoints,
                color: AppColors.reward,
              ),
              const SizedBox(height: 20),
              _buildInsightList(
                context,
                title: '개선이 필요한 항목 🚀',
                items: insight.lowMentionTips,
                color: AppColors.danger,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightSection(BuildContext context, {
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ],
    );
  }

  Widget _buildInsightList(BuildContext context, {
    required String title,
    required List<String> items,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return AppColors.reward;
    if (score >= 60) return Colors.amber;
    return AppColors.danger;
  }
}
