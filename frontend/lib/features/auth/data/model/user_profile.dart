class CustomerProfile {
  final int customerId;
  final String email;
  final String name;
  final String nickname;
  final String phone;
  final String defaultAddress;
  final String detailAddress;

  CustomerProfile({
    required this.customerId,
    required this.email,
    required this.name,
    required this.nickname,
    required this.phone,
    required this.defaultAddress,
    required this.detailAddress,
  });

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      customerId: json['customerId'],
      email: json['email'],
      name: json['name'],
      nickname: json['nickname'],
      phone: json['phone'],
      defaultAddress: json['defaultAddress'],
      detailAddress: json['detailAddress'] ?? '',
    );
  }
}

class BusinessProfile {
  final int businessId;
  final String email;
  final String name;
  final String ownerName;
  final String businessNumber;
  final String? bankCode;
  final String? accountNo;

  BusinessProfile({
    required this.businessId,
    required this.email,
    required this.name,
    required this.ownerName,
    required this.businessNumber,
    this.bankCode,
    this.accountNo,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      businessId: json['businessId'],
      email: json['email'],
      name: json['name'],
      ownerName: json['ownerName'],
      businessNumber: json['businessNumber'],
      bankCode: json['bankCode'],
      accountNo: json['accountNo'],
    );
  }
}
