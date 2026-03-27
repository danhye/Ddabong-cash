class OwnerAnalysisResponse {
  final int totalReviews;
  final String analysisMode;
  final BalanceData balanceData;
  final AiInsight aiInsight;

  OwnerAnalysisResponse({
    required this.totalReviews,
    required this.analysisMode,
    required this.balanceData,
    required this.aiInsight,
  });

  factory OwnerAnalysisResponse.fromJson(Map<String, dynamic> json) {
    return OwnerAnalysisResponse(
      totalReviews: json['totalReviews'] ?? 0,
      analysisMode: json['analysisMode'] ?? 'LIGHT',
      balanceData: BalanceData.fromJson(json['balanceData'] ?? {}),
      aiInsight: AiInsight.fromJson(json['aiInsight'] ?? {}),
    );
  }
}

class BalanceData {
  final List<String> radarLabels;
  final List<int> radarScores;
  final List<int> mentionCounts;

  BalanceData({
    required this.radarLabels,
    required this.radarScores,
    required this.mentionCounts,
  });

  factory BalanceData.fromJson(Map<String, dynamic> json) {
    return BalanceData(
      radarLabels: List<String>.from(json['radarLabels'] ?? []),
      radarScores: List<int>.from(json['radarScores'] ?? []),
      mentionCounts: List<int>.from(json['mentionCounts'] ?? []),
    );
  }
}

class AiInsight {
  final String summaryText;
  final List<String> lowMentionTips;
  final List<String> improvementPoints;

  AiInsight({
    required this.summaryText,
    required this.lowMentionTips,
    required this.improvementPoints,
  });

  factory AiInsight.fromJson(Map<String, dynamic> json) {
    return AiInsight(
      summaryText: json['summaryText'] ?? '',
      lowMentionTips: List<String>.from(json['lowMentionTips'] ?? []),
      improvementPoints: List<String>.from(json['improvementPoints'] ?? []),
    );
  }
}
