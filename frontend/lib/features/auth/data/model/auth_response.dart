class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final int? userId;
  final String? nickname;
  final String? ownerName;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    this.userId,
    this.nickname,
    this.ownerName,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      userId: json['customerId'] ?? json['businessId'],
      nickname: json['nickname'],
      ownerName: json['ownerName'],
    );
  }
}
