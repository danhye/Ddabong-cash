import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/ai_analysis_model.dart';

class AiRepository {
  final Dio _dio = DioProvider.dio;

  Future<AiReviewAnalysis?> getConsumerAnalysis(int storeId) async {
    try {
      final fullUrl = '${_dio.options.baseUrl}/api/ai/consumer/analysis/$storeId';
      print('Fetching AI Analysis from: $fullUrl');
      final response = await _dio.get('/api/ai/consumer/analysis/$storeId');
      print('AI Analysis Response Status: ${response.statusCode}');
      
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }
      print('AI Analysis Data: ${json['data']}');

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        if (json['data'] == null) {
          print('AI Analysis data is null');
          return null;
        }
        return AiReviewAnalysis.fromJson(json['data']);
      }
      print('AI Analysis failed: ${json['message']}');
      return null;
    } catch (e) {
      print('AI Analysis catch error: $e');
      return null;
    }
  }
}
