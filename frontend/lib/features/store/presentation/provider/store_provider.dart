import 'package:flutter/material.dart';
import '../../data/model/store_model.dart';
import '../../data/repository/store_repository.dart';
import 'store_state.dart';

class StoreProvider with ChangeNotifier {
  final StoreRepository _repository = StoreRepository();
  StoreState _state = StoreState();

  StoreState get state => _state;

  Future<void> fetchStores({String? keyword}) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final stores = await _repository.getStores(keyword: keyword);
      _state = _state.copyWith(stores: stores, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<void> fetchStoreDetail(int storeId) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final detail = await _repository.getStoreDetail(storeId);
      final menus = await _repository.getStoreMenus(storeId);
      _state = _state.copyWith(
        selectedStore: detail,
        menus: menus,
        isLoading: false,
      );
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }
}
