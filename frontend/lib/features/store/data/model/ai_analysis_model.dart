class AiReviewAnalysis {
  final String overallSummary;
  final List<PositiveTag> topPositiveTags;
  final List<String> situationTags;

  AiReviewAnalysis({
    required this.overallSummary,
    required this.topPositiveTags,
    required this.situationTags,
  });

  factory AiReviewAnalysis.fromJson(Map<String, dynamic> json) {
    try {
      print('Parsing AiReviewAnalysis from JSON: $json');
      var analysis = AiReviewAnalysis(
        overallSummary: json['overallSummary'] ?? '',
        topPositiveTags: (json['topPositiveTags'] as List?)
                ?.map((e) => PositiveTag.fromJson(e))
                .toList() ??
            [],
        situationTags: (json['situationTags'] as List?)?.cast<String>() ?? [],
      );
      print('Parsed analysis: summary=${analysis.overallSummary}, tagsCount=${analysis.topPositiveTags.length}');
      return analysis;
    } catch (e) {
      print('AiReviewAnalysis.fromJson Error: $e');
      rethrow;
    }
  }
}

class PositiveTag {
  final String name;
  final int freq;

  PositiveTag({
    required this.name,
    required this.freq,
  });

  factory PositiveTag.fromJson(Map<String, dynamic> json) {
    return PositiveTag(
      name: json['name'] ?? '',
      freq: json['freq'] ?? 0,
    );
  }
}
