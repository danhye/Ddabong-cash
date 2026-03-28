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

  Future<void> fetchMyStores() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final myStores = await _repository.getMyStores();
      _state = _state.copyWith(myStores: myStores, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<void> fetchOwnerAnalysis(int storeId) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final report = await _repository.getOwnerAnalysis(storeId);
      _state = _state.copyWith(analysisReport: report, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  // --- Business Menu Management ---

  Future<void> fetchBusinessStoreMenus(int storeId) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final menus = await _repository.getBusinessStoreMenus(storeId);
      _state = _state.copyWith(menus: menus, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<MenuInfo?> fetchMenuDetail(int storeId, int menuId) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final menu = await _repository.getMenuDetail(storeId, menuId);
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return menu;
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
      notifyListeners();
      return null;
    }
  }

  Future<bool> createMenu(int storeId, String name, int price, String? imageUrl) async {
    final data = {
      'menuName': name,
      'price': price,
      'menuImage': imageUrl,
    };
    final success = await _repository.createMenu(storeId, data);
    if (success) {
      await fetchBusinessStoreMenus(storeId);
    }
    return success;
  }

  Future<bool> updateMenu(int storeId, int menuId, String name, int price, String? imageUrl) async {
    final data = {
      'menuName': name,
      'price': price,
      'menuImage': imageUrl,
    };
    final success = await _repository.updateMenu(storeId, menuId, data);
    if (success) {
      await fetchBusinessStoreMenus(storeId);
    }
    return success;
  }

  Future<bool> updateMenuStatus(int storeId, int menuId, String status) async {
    final success = await _repository.updateMenuStatus(storeId, menuId, status);
    if (success) {
      await fetchBusinessStoreMenus(storeId);
    }
    return success;
  }

  Future<String?> uploadMenuImage(String filePath) async {
    return await _repository.uploadMenuImage(filePath);
  }
}
