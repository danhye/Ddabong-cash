class Env {
  static const bool isProd = bool.fromEnvironment('dart.vm.product');

  static String get baseUrl {
    if (isProd) {
      return "https://j14a108.p.ssafy.io";
    } else {
      return "http://10.0.2.2:8080";
    }
  }
}