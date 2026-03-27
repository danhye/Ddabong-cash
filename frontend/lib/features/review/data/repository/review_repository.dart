import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/review_model.dart';

class ReviewRepository {
  final Dio _dio = DioProvider.dio;

  Future<ReviewListResponse?> getStoreReviews(int storeId, {int page = 0, int size = 20}) async {
    try {
      print('Fetching reviews for storeId: $storeId');
      final response = await _dio.get('/api/stores/$storeId/reviews', queryParameters: {
        'page': page,
        'size': size,
      });
      print('Review API Status: ${response.statusCode}');
      print('Review API Data: ${response.data}');

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return ReviewListResponse.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createReview(Map<String, dynamic> data) async {
    try {
      print('토큰: ${_dio.options.headers['Authorization']}'); 
      final response = await _dio.post('/api/reviews', data: data);
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      return response.statusCode == 201 || (response.statusCode == 200 && json['code'] == 'SUCCESS');
    } catch (e) {
      print('Review Submit Error: $e');
      return false;
    }
  }
}
