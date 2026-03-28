class ExchangeHistoryResponse {
  final List<ExchangeHistoryItem> exchanges;
  final int totalCount;
  final int page;
  final int size;

  ExchangeHistoryResponse({
    required this.exchanges,
    required this.totalCount,
    required this.page,
    required this.size,
  });

  factory ExchangeHistoryResponse.fromJson(Map<String, dynamic> json) {
    return ExchangeHistoryResponse(
      exchanges: (json['exchanges'] as List)
          .map((e) => ExchangeHistoryItem.fromJson(e))
          .toList(),
      totalCount: json['totalCount'] ?? 0,
      page: json['page'] ?? 0,
      size: json['size'] ?? 20,
    );
  }
}

class ExchangeHistoryItem {
  final int exchangeId;
  final int exchangeAmount;
  final String exchangeStatus;
  final String bankCode;
  final String accountNumber;
  final String? failReason;
  final DateTime requestedAt;
  final DateTime? processedAt;

  ExchangeHistoryItem({
    required this.exchangeId,
    required this.exchangeAmount,
    required this.exchangeStatus,
    required this.bankCode,
    required this.accountNumber,
    this.failReason,
    required this.requestedAt,
    this.processedAt,
  });

  factory ExchangeHistoryItem.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) return DateTime.parse(value);
      if (value is List) {
        return DateTime(
          value[0],
          value[1],
          value[2],
          value.length > 3 ? value[3] : 0,
          value.length > 4 ? value[4] : 0,
          value.length > 5 ? value[5] : 0,
        );
      }
      return DateTime.now();
    }

    return ExchangeHistoryItem(
      exchangeId: json['exchangeId'],
      exchangeAmount: json['exchangeAmount'],
      exchangeStatus: json['exchangeStatus'],
      bankCode: json['bankCode'],
      accountNumber: json['accountNumber'],
      failReason: json['failReason'],
      requestedAt: parseDateTime(json['requestedAt']),
      processedAt: json['processedAt'] != null ? parseDateTime(json['processedAt']) : null,
    );
  }

  String get statusLabel {
    switch (exchangeStatus) {
      case 'PENDING':
        return '환전 신청';
      case 'PROCESSING':
        return '처리 중';
      case 'COMPLETED':
        return '환전 완료';
      case 'FAILED':
        return '환전 실패';
      default:
        return exchangeStatus;
    }
  }
}
