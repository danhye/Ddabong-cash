import 'package:flutter/material.dart';
import '../../data/model/ai_analysis_model.dart';
import '../../data/repository/ai_repository.dart';

class AiAnalysisState {
  final AiReviewAnalysis? analysis;
  final bool isLoading;
  final String? errorMessage;

  AiAnalysisState({
    this.analysis,
    this.isLoading = false,
    this.errorMessage,
  });

  AiAnalysisState copyWith({
    AiReviewAnalysis? analysis,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AiAnalysisState(
      analysis: analysis ?? this.analysis,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AiAnalysisProvider extends ChangeNotifier {
  final AiRepository _repository = AiRepository();
  AiAnalysisState _state = AiAnalysisState();

  AiAnalysisState get state => _state;

  Future<void> fetchAnalysis(int storeId) async {
    print('AiAnalysisProvider: Fetching analysis for storeId $storeId');
    _state = _state.copyWith(isLoading: true, analysis: null);
    notifyListeners();

    final response = await _repository.getConsumerAnalysis(storeId);
    
    if (response != null) {
      print('AiAnalysisProvider: Received analysis for storeId $storeId');
      _state = _state.copyWith(
        analysis: response,
        isLoading: false,
      );
    } else {
      print('AiAnalysisProvider: No analysis found or error for storeId $storeId');
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: '해당 가게의 AI 분석 리포트가 아직 생성되지 않았습니다.',
      );
    }
    notifyListeners();
  }
}
