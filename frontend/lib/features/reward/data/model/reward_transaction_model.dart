class RewardHistory {
  final int totalReward;
  final List<RewardTransaction> rewards;
  final int totalCount;
  final int page;
  final int size;

  RewardHistory({
    required this.totalReward,
    required this.rewards,
    required this.totalCount,
    required this.page,
    required this.size,
  });

  factory RewardHistory.fromJson(Map<String, dynamic> json) {
    return RewardHistory(
      totalReward: json['totalReward'],
      rewards: (json['rewards'] as List)
          .map((e) => RewardTransaction.fromJson(e))
          .toList(),
      totalCount: json['totalCount'],
      page: json['page'],
      size: json['size'],
    );
  }
}

class RewardTransaction {
  final int rewardTransactionId;
  final String rewardType; // REVIEWER, LIKER
  final int rewardAmount;
  final String storeName;
  final int? reviewId;
  final int? orderId;
  final DateTime createdAt;

  RewardTransaction({
    required this.rewardTransactionId,
    required this.rewardType,
    required this.rewardAmount,
    required this.storeName,
    required this.createdAt,
    this.reviewId,
    this.orderId,
  });

  factory RewardTransaction.fromJson(Map<String, dynamic> json) {
    return RewardTransaction(
      rewardTransactionId: json['rewardTransactionId'],
      rewardType: json['rewardType'],
      rewardAmount: json['rewardAmount'],
      storeName: json['storeName'],
      reviewId: json['reviewId'],
      orderId: json['orderId'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  String get typeLabel {
    switch (rewardType) {
      case 'REVIEWER':
        return '리뷰 작성 보상';
      case 'LIKER':
        return '좋아요 보상';
      default:
        return rewardType;
    }
  }
}
