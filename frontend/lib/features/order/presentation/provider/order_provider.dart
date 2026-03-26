import 'package:flutter/material.dart';
import '../../data/repository/order_repository.dart';
import 'order_state.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();
  OrderState _state = OrderState();

  OrderState get state => _state;

  Future<void> fetchMyOrders() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final orders = await _repository.getMyOrders();
      _state = _state.copyWith(orders: orders, isLoading: false);
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }
}
