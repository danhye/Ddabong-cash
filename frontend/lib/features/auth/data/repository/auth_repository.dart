import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/constants/api_constants.dart';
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
      
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (json['code'] == 'SUCCESS') {
        final data = json['data'];
        if (data == null) {
          throw Exception('Login successful but data field is null');
        }
        return AuthResponse.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception(json['message'] ?? 'Login failed with unknown error');
      }
    } catch (e) {
      print('AuthRepository.loginCustomer error: $e');
      rethrow;
    }
  }

  Future<AuthResponse> loginBusiness(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.businessLogin,
        data: request.toJson(),
      );
      
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (json['code'] == 'SUCCESS') {
        final data = json['data'];
        if (data == null) {
          throw Exception('Login successful but data field is null');
        }
        return AuthResponse.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception(json['message'] ?? 'Login failed with unknown error');
      }
    } catch (e) {
      print('AuthRepository.loginBusiness error: $e');
      rethrow;
    }
  }

  Future<void> signupCustomer(CustomerSignupRequest request) async {
    await _dio.post(
      ApiConstants.customerSignup,
      data: request.toJson(),
    );
  }

  Future<void> signupBusiness(BusinessSignupRequest request) async {
    await _dio.post(
      ApiConstants.businessSignup,
      data: request.toJson(),
    );
  }

  Future<CustomerProfile> fetchCustomerProfile() async {
    final response = await _dio.get(ApiConstants.customerMe);
    final json = response.data as Map<String, dynamic>;
    return CustomerProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<BusinessProfile> fetchBusinessProfile() async {
    final response = await _dio.get(ApiConstants.businessMe);
    final json = response.data as Map<String, dynamic>;
    return BusinessProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<void> updateCustomerProfile(CustomerUpdateRequest request) async {
    await _dio.patch(
      ApiConstants.customerMe,
      data: request.toJson(),
    );
  }

  Future<void> updateBusinessProfile(BusinessUpdateRequest request) async {
    await _dio.patch(
      ApiConstants.businessMe,
      data: request.toJson(),
    );
  }
}
