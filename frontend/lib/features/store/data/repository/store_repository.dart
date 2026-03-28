import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/store_model.dart';
import 'package:flutter_application_1/features/report/data/model/analysis_model.dart';

class StoreRepository {
  final Dio _dio = DioProvider.dio;

  Future<List<StoreInfo>> getStores({int page = 0, int size = 20, String? keyword}) async {
    try {
      final response = await _dio.get('/api/stores', queryParameters: {
        'page': page,
        'size': size,
        'keyword': keyword,
      });

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        final List<dynamic> storeList = json['data']['stores'];
        return storeList.map((e) => StoreInfo.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<StoreDetail?> getStoreDetail(int storeId) async {
    try {
      final response = await _dio.get('/api/stores/$storeId');

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return StoreDetail.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<MenuInfo>> getStoreMenus(int storeId) async {
    try {
      final response = await _dio.get('/api/stores/$storeId/menus');

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        final List<dynamic> menuList = json['data']['menus'];
        return menuList.map((e) => MenuInfo.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<StoreInfo>> getMyStores() async {
    try {
      final response = await _dio.get('/api/businesses/me/stores');

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        final List<dynamic> storeList = json['data']['stores'];
        return storeList.map((e) => StoreInfo.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<OwnerAnalysisResponse?> getOwnerAnalysis(int storeId) async {
    try {
      final response = await _dio.get('/api/ai/owner/analysis/$storeId');
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return OwnerAnalysisResponse.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // --- Business Menu Management ---

  Future<List<MenuInfo>> getBusinessStoreMenus(int storeId) async {
    try {
      final response = await _dio.get('/api/businesses/me/stores/$storeId/menus');
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        final List<dynamic> menuList = json['data'];
        return menuList.map((e) => MenuInfo.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<MenuInfo?> getMenuDetail(int storeId, int menuId) async {
    try {
      final response = await _dio.get('/api/businesses/me/stores/$storeId/menus/$menuId');
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return MenuInfo.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createMenu(int storeId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/api/businesses/me/stores/$storeId/menus', data: data);
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      return response.statusCode == 201 || (response.statusCode == 200 && json['code'] == 'SUCCESS');
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateMenu(int storeId, int menuId, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/api/businesses/me/stores/$storeId/menus/$menuId', data: data);
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      return response.statusCode == 200 && json['code'] == 'SUCCESS';
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateMenuStatus(int storeId, int menuId, String status) async {
    try {
      final response = await _dio.patch(
        '/api/businesses/me/stores/$storeId/menus/$menuId/status',
        data: {'menuStatus': status},
      );
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      return response.statusCode == 200 && json['code'] == 'SUCCESS';
    } catch (e) {
      return false;
    }
  }

  Future<String?> uploadMenuImage(String filePath) async {
    try {
      String fileName = filePath.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post('/api/files/upload', data: formData);
      final json = response.data is String ? jsonDecode(response.data) : response.data;

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return json['data']['fileUrl'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
