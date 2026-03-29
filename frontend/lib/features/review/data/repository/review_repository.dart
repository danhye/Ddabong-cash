import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/review_model.dart';
import 'package:image_picker/image_picker.dart';

class ReviewRepository {
  final Dio _dio = DioProvider.dio;

  Future<ReviewListResponse?> getStoreReviews(int storeId, {int page = 0, int size = 20}) async {
    print('DEBUG: ReviewRepository.getStoreReviews for storeId: $storeId');
    try {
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

  Future<String?> uploadFile(XFile xFile) async {
    try {
      final bytes = await xFile.readAsBytes();
      final fileName = xFile.name;
      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(bytes, filename: fileName),
      });
      final response = await _dio.post('/api/files/upload', data: formData);
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return json['data']['fileUrl'];
      }
      return null;
    } catch (e) {
      print('File Upload Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> likeReview(int reviewId, int orderId) async {
    try {
      final response = await _dio.post(
        '/api/reviews/$reviewId/likes',
        data: {
          'orderId': orderId,
        },
        options: Options(
          headers: {
            'Idempotency-Key': DateTime.now().millisecondsSinceEpoch.toString(),
          },
        ),
      );
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      if ((response.statusCode == 200 || response.statusCode == 201) && json['code'] == 'SUCCESS') {
        return {'success': true};
      }
      return {
        'success': false, 
        'code': json['code'], // Include code here!
        'message': json['message'] ?? '알 수 없는 오류가 발생했습니다.'
      };
    } catch (e) {
      print('Review Like Error: $e');
      String? errorMessage;
      String? errorCode;
      
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          errorMessage = data['message']?.toString();
          errorCode = data['code']?.toString();
        }
      }
      return {
        'success': false, 
        'code': errorCode,
        'message': errorMessage ?? '좋아요 반영에 실패했습니다. (할당량 초과 또는 만료)',
      };
    }
  }

  Future<ReviewContractOnchainResponse?> getContractOnchain(int contractId) async {
    try {
      final response = await _dio.get('/api/contracts/$contractId/onchain');
      final json = response.data is String ? jsonDecode(response.data) : response.data;
      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return ReviewContractOnchainResponse.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      print('Fetch Onchain Info Error: $e');
      return null;
    }
  }
}
