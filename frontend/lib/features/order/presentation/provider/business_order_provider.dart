import 'package:flutter/material.dart';
import '../../data/model/business_order_model.dart';
import '../../data/repository/business_order_repository.dart';

class BusinessOrderProvider extends ChangeNotifier {
  final BusinessOrderRepository _repository = BusinessOrderRepository();
  
  List<BusinessOrderSummary> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<BusinessOrderSummary> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchOrders({int? storeId, String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _repository.getBusinessOrders(storeId: storeId, status: status);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmOrder(int orderId) async {
    final success = await _repository.confirmOrder(orderId);
    if (success) {
      // Update local state if needed, or just re-fetch
      return true;
    }
    return false;
  }

  Future<bool> deliverOrder(int orderId) async {
    final success = await _repository.deliverOrder(orderId);
    if (success) {
      return true;
    }
    return false;
  }

  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    final success = await _repository.cancelOrder(orderId, reason: reason);
    if (success) {
      return true;
    }
    return false;
  }
}
