import '../../data/model/store_model.dart';
import 'package:flutter_application_1/features/report/data/model/analysis_model.dart';

class StoreState {
  final List<StoreInfo> stores;
  final List<StoreInfo> myStores;
  final StoreDetail? selectedStore;
  final List<MenuInfo> menus;
  final bool isLoading;
  final String? error;
  final OwnerAnalysisResponse? analysisReport;

  StoreState({
    this.stores = const [],
    this.myStores = const [],
    this.selectedStore,
    this.menus = const [],
    this.isLoading = false,
    this.error,
    this.analysisReport,
  });

  StoreState copyWith({
    List<StoreInfo>? stores,
    List<StoreInfo>? myStores,
    StoreDetail? selectedStore,
    List<MenuInfo>? menus,
    bool? isLoading,
    String? error,
    OwnerAnalysisResponse? analysisReport,
  }) {
    return StoreState(
      stores: stores ?? this.stores,
      myStores: myStores ?? this.myStores,
      selectedStore: selectedStore ?? this.selectedStore,
      menus: menus ?? this.menus,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      analysisReport: analysisReport ?? this.analysisReport,
    );
  }
}
