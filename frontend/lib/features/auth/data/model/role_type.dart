enum RoleType {
  customer,
  business,
}

extension RoleTypeExtension on RoleType {
  String get label => this == RoleType.customer ? '일반고객' : '점주';
  String get value => this == RoleType.customer ? 'CUSTOMER' : 'BUSINESS';
}
