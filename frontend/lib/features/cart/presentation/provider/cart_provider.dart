import 'package:flutter/material.dart';
import '../../data/model/cart_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  int? _currentStoreId;
  String? _currentStoreName;
  bool _reviewContractAgreed = false;

  List<CartItem> get items => _items;
  int? get currentStoreId => _currentStoreId;
  String? get currentStoreName => _currentStoreName;
  bool get reviewContractAgreed => _reviewContractAgreed;

  void setReviewContractAgreed(bool value) {
    _reviewContractAgreed = value;
    notifyListeners();
  }

  int get totalAmount {
    return _items.fold<int>(0, (int sum, CartItem item) => sum + item.totalAmount);
  }

  int get itemCount {
    return _items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);
  }

  void addToCart(CartItem newItem) {
    if (_currentStoreId != null && _currentStoreId != newItem.storeId) {
      // Different store, skip or handle (usually prompt in UI)
      return;
    }

    if (_currentStoreId == null) {
      _currentStoreId = newItem.storeId;
      _currentStoreName = newItem.storeName;
    }

    final index = _items.indexWhere((item) => item.menuId == newItem.menuId);
    if (index >= 0) {
      _items[index].quantity += newItem.quantity;
    } else {
      _items.add(newItem);
    }
    notifyListeners();
  }

  void removeFromCart(int menuId) {
    _items.removeWhere((item) => item.menuId == menuId);
    if (_items.isEmpty) {
      _currentStoreId = null;
      _currentStoreName = null;
    }
    notifyListeners();
  }

  void updateQuantity(int menuId, int delta) {
    final index = _items.indexWhere((item) => item.menuId == menuId);
    if (index >= 0) {
      _items[index].quantity += delta;
      if (_items[index].quantity <= 0) {
        removeFromCart(menuId);
      } else {
        notifyListeners();
      }
    }
  }

  void clearCart() {
    _items.clear();
    _currentStoreId = null;
    _currentStoreName = null;
    _reviewContractAgreed = false;
    notifyListeners();
  }
}
