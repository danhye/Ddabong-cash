import 'package:flutter/material.dart';
import '../../data/repository/order_repository.dart';
import '../../data/model/order_model.dart';
import 'order_state.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();
  OrderState _state = OrderState();

  OrderState get state => _state;

  Future<void> fetchMyOrders() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final data = await _repository.getMyOrders();
      if (data != null) {
        final List<dynamic> orderList = data['orders'];
        final orders = orderList.map((e) => OrderInfo.fromJson(e)).toList();
        final totalLikes = data['totalLikes'] ?? 0;
        
        _state = _state.copyWith(
          orders: orders,
          totalLikes: totalLikes,
          isLoading: false
        );
      } else {
        _state = _state.copyWith(isLoading: false, error: '주문 내역을 불러올 수 없습니다.');
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<void> fetchOrderDetail(int orderId) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final json = await _repository.getOrderDetail(orderId);
      if (json != null) {
        final orderDetail = OrderDetail.fromJson(json);
        _state = _state.copyWith(orderDetail: orderDetail, isLoading: false);
      } else {
        _state = _state.copyWith(isLoading: false, error: '주문 상세 정보를 불러올 수 없습니다.');
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<bool> createOrder({
    required int storeId,
    required bool reviewContractAgreed,
    required int storeRewardAmount,
    required List<Map<String, dynamic>> items,
  }) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final success = await _repository.createOrder(
        storeId: storeId,
        reviewContractAgreed: reviewContractAgreed,
        storeRewardAmount: storeRewardAmount,
        orderItems: items,
      );
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return success;
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
      notifyListeners();
      return false;
    }
  }
}
