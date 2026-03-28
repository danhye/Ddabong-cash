import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/account_model.dart';
import 'dart:convert';

class AccountRepository {
  final Dio _dio = DioProvider.dio;

  Future<AccountModel?> getAccount() async {
    try {
      final response = await _dio.get('/api/customers/me/account');
      
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return AccountModel.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
