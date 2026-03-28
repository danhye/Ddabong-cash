class CustomerUpdateRequest {
  final String? nickname;
  final String? phone1;
  final String? phone2;
  final String? phone3;
  final String? defaultAddress;
  final String? detailAddress;

  CustomerUpdateRequest({
    this.nickname,
    this.phone1,
    this.phone2,
    this.phone3,
    this.defaultAddress,
    this.detailAddress,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (nickname != null) data['nickname'] = nickname;
    if (phone1 != null) data['phone1'] = phone1;
    if (phone2 != null) data['phone2'] = phone2;
    if (phone3 != null) data['phone3'] = phone3;
    if (defaultAddress != null) data['defaultAddress'] = defaultAddress;
    if (detailAddress != null) data['detailAddress'] = detailAddress;
    return data;
  }
}

class BusinessUpdateRequest {
  final String? name;
  final String? ownerName;
  final String? bankCode;
  final String? accountNo;

  BusinessUpdateRequest({
    this.name,
    this.ownerName,
    this.bankCode,
    this.accountNo,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (ownerName != null) data['ownerName'] = ownerName;
    if (bankCode != null) data['bankCode'] = bankCode;
    if (accountNo != null) data['accountNo'] = accountNo;
    return data;
  }
}
