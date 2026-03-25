class CustomerSignupRequest {
  final String email;
  final String password;
  final String name;
  final String nickname;
  final String phone1;
  final String phone2;
  final String phone3;
  final String defaultAddress;
  final String? detailAddress;

  CustomerSignupRequest({
    required this.email,
    required this.password,
    required this.name,
    required this.nickname,
    required this.phone1,
    required this.phone2,
    required this.phone3,
    required this.defaultAddress,
    this.detailAddress,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'name': name,
        'nickname': nickname,
        'phone1': phone1,
        'phone2': phone2,
        'phone3': phone3,
        'defaultAddress': defaultAddress,
        'detailAddress': detailAddress,
      };
}

class BusinessSignupRequest {
  final String email;
  final String password;
  final String name;
  final String businessNumber;
  final String ownerName;

  BusinessSignupRequest({
    required this.email,
    required this.password,
    required this.name,
    required this.businessNumber,
    required this.ownerName,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'name': name,
        'businessNumber': businessNumber,
        'ownerName': ownerName,
      };
}
