import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/auth/data/model/auth_response.dart';
import 'package:flutter_application_1/features/auth/data/model/login_request.dart';
import 'package:flutter_application_1/features/auth/data/model/role_type.dart';
import 'package:flutter_application_1/features/auth/data/model/signup_request.dart';
import 'package:flutter_application_1/features/auth/data/model/user_profile.dart';
import 'package:flutter_application_1/features/auth/data/model/user_update_request.dart';
import 'package:flutter_application_1/features/auth/data/repository/auth_repository.dart';
import 'package:flutter_application_1/core/storage/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  
  bool _isLoading = false;
  RoleType? _role;
  CustomerProfile? _customerProfile;
  BusinessProfile? _businessProfile;
  Map<String, dynamic>? _account;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _role != null;
  RoleType? get role => _role;
  CustomerProfile? get customerProfile => _customerProfile;
  BusinessProfile? get businessProfile => _businessProfile;
  Map<String, dynamic>? get account => _account;

  Future<bool> tryAutoLogin() async {
    final token = await SecureStorageService.getAccessToken();
    final roleStr = await SecureStorageService.getRole();
    if (token != null && roleStr != null) {
      _role = roleStr == 'CUSTOMER' ? RoleType.customer : RoleType.business;
      if (_role == RoleType.customer) {
        _customerProfile = await _repository.fetchCustomerProfile();
        await fetchAccount();
      } else {
        _businessProfile = await _repository.fetchBusinessProfile();
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> login(String email, String password, RoleType role) async {
    _isLoading = true;
    notifyListeners();

    try {
      final request = LoginRequest(email: email, password: password);
      AuthResponse response;
      
      if (role == RoleType.customer) {
        response = await _repository.loginCustomer(request);
      } else {
        response = await _repository.loginBusiness(request);
      }

      print('Saving tokens: ${response.accessToken.substring(0, 10)}...');
      await SecureStorageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        role: role.value,
      );
      print('Tokens saved successfully');

      _role = role;
      if (role == RoleType.customer) {
        _customerProfile = await _repository.fetchCustomerProfile();
        await fetchAccount();
      } else {
        _businessProfile = await _repository.fetchBusinessProfile();
      }
      notifyListeners();
    } catch (e) {
      print('AuthProvider login error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signupCustomer(CustomerSignupRequest request) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.signupCustomer(request);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signupBusiness(BusinessSignupRequest request) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.signupBusiness(request);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      if (_role == RoleType.customer) {
        await _repository.logoutCustomer();
      } else if (_role == RoleType.business) {
        await _repository.logoutBusiness();
      }
    } catch (e) {
      print('Logout API error: $e');
    } finally {
      _role = null;
      _customerProfile = null;
      _businessProfile = null;
      await SecureStorageService.clearAll();
      notifyListeners();
    }
  }

  Future<void> deactivate() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_role == RoleType.customer) {
        await _repository.deleteCustomer();
      } else if (_role == RoleType.business) {
        await _repository.deleteBusiness();
      }
      await logout();
    } catch (e) {
      print('Deactivate API error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCustomerProfile(CustomerUpdateRequest request) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateCustomerProfile(request);
      _customerProfile = await _repository.fetchCustomerProfile();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBusinessProfile(BusinessUpdateRequest request) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.updateBusinessProfile(request);
      _businessProfile = await _repository.fetchBusinessProfile();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerBusinessAccount(String bankCode, String accountNo) async {
    _isLoading = true;
    notifyListeners();
    try {
      final request = BusinessUpdateRequest(
        bankCode: bankCode,
        accountNo: accountNo,
      );
      await _repository.updateBusinessProfile(request);
      _businessProfile = await _repository.fetchBusinessProfile();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerAccount(String bankCode, String accountNo, String authCode) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.confirmAccountAuth(accountNo, authCode);
      if (_role == RoleType.customer) {
        _customerProfile = await _repository.fetchCustomerProfile();
        await fetchAccount();
      }
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> requestAccountAuth(String bankCode, String accountNo) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _repository.requestAccountAuth(bankCode, accountNo);
      final data = response['data'] as Map<String, dynamic>;
      return data['authCode'] as String;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAccount() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _repository.fetchAccount();
      _account = response['data'] as Map<String, dynamic>?;
      notifyListeners();
    } catch (e) {
      print('AuthProvider.fetchAccount error: $e');
      _account = null;
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
