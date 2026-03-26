import '../../data/model/store_model.dart';

class StoreState {
  final List<StoreInfo> stores;
  final StoreDetail? selectedStore;
  final List<MenuInfo> menus;
  final bool isLoading;
  final String? error;

  StoreState({
    this.stores = const [],
    this.selectedStore,
    this.menus = const [],
    this.isLoading = false,
    this.error,
  });

  StoreState copyWith({
    List<StoreInfo>? stores,
    StoreDetail? selectedStore,
    List<MenuInfo>? menus,
    bool? isLoading,
    String? error,
  }) {
    return StoreState(
      stores: stores ?? this.stores,
      selectedStore: selectedStore ?? this.selectedStore,
      menus: menus ?? this.menus,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
