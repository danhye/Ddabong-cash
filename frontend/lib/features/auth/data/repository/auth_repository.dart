import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/constants/api_constants.dart';
import 'package:flutter_application_1/core/exceptions/auth_exception.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import 'package:flutter_application_1/features/auth/data/model/auth_response.dart';
import 'package:flutter_application_1/features/auth/data/model/login_request.dart';
import 'package:flutter_application_1/features/auth/data/model/signup_request.dart';
import 'package:flutter_application_1/features/auth/data/model/user_profile.dart';
import 'package:flutter_application_1/features/auth/data/model/user_update_request.dart';

class AuthRepository {
  final Dio _dio = DioProvider.dio;

  Future<AuthResponse> loginCustomer(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.customerLogin,
        data: request.toJson(),
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<AuthResponse> loginBusiness(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.businessLogin,
        data: request.toJson(),
      );
      return _handleAuthResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> signupCustomer(CustomerSignupRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.customerSignup,
        data: request.toJson(),
      );
      _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> signupBusiness(BusinessSignupRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.businessSignup,
        data: request.toJson(),
      );
      _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CustomerProfile> fetchCustomerProfile() async {
    try {
      final response = await _dio.get(ApiConstants.customerMe);
      final json = _checkSuccess(response);
      return CustomerProfile.fromJson(json['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BusinessProfile> fetchBusinessProfile() async {
    try {
      final response = await _dio.get(ApiConstants.businessMe);
      final json = _checkSuccess(response);
      return BusinessProfile.fromJson(json['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> updateCustomerProfile(CustomerUpdateRequest request) async {
    try {
      final response = await _dio.patch(
        ApiConstants.customerMe,
        data: request.toJson(),
      );
      _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> updateBusinessProfile(BusinessUpdateRequest request) async {
    try {
      final response = await _dio.patch(
        ApiConstants.businessMe,
        data: request.toJson(),
      );
      _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> logoutCustomer() async {
    await _dio.post(ApiConstants.customerLogout);
  }

  Future<void> logoutBusiness() async {
    await _dio.post(ApiConstants.businessLogout);
  }

  Future<void> deleteCustomer() async {
    await _dio.delete(ApiConstants.customerMe);
  }

  Future<void> deleteBusiness() async {
    await _dio.delete(ApiConstants.businessMe);
  }

  Future<Map<String, dynamic>> requestAccountAuth(String bankCode, String accountNo) async {
    try {
      final response = await _dio.post(
        ApiConstants.customerAccountAuth,
        data: {
          'bankCode': bankCode,
          'accountNo': accountNo,
        },
      );
      return _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> confirmAccountAuth(String accountNo, String authCode) async {
    try {
      final response = await _dio.post(
        ApiConstants.customerAccount,
        data: {
          'accountNo': accountNo,
          'authCode': authCode,
        },
      );
      return _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> fetchAccount() async {
    try {
      final response = await _dio.get(ApiConstants.customerAccount);
      return _checkSuccess(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // --- Helpers ---

  AuthResponse _handleAuthResponse(Response response) {
    final json = _checkSuccess(response);
    final data = json['data'];
    if (data == null) {
      throw AuthException(code: 'NULL_DATA', message: '데이터를 불러올 수 없습니다.');
    }
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Map<String, dynamic> _checkSuccess(Response response) {
    final dynamic responseData = response.data;
    Map<String, dynamic> json;
    
    if (responseData is String) {
      json = jsonDecode(responseData);
    } else {
      json = responseData as Map<String, dynamic>;
    }

    if (json['code'] == 'SUCCESS') {
      return json;
    } else {
      throw AuthException(
        code: json['code'] ?? 'ERROR',
        message: json['message'] ?? '잠시 후 다시 시도해주세요.',
      );
    }
  }

  AuthException _handleDioError(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic>) {
        return AuthException(
          code: data['code']?.toString() ?? 'API_ERROR',
          message: data['message']?.toString() ?? '요청 처리 중 오류가 발생했습니다.',
        );
      }
    }
    return AuthException(code: 'NETWORK_ERROR', message: '네트워크 연결 상태를 확인해주세요.');
  }
}
