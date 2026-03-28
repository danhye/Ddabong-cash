import '../../data/model/order_model.dart';

class OrderState {
  final List<OrderInfo> orders;
  final OrderDetail? orderDetail;
  final int totalLikes;
  final bool isLoading;
  final String? error;

  OrderState({
    this.orders = const [],
    this.orderDetail,
    this.totalLikes = 0,
    this.isLoading = false,
    this.error,
  });

  OrderState copyWith({
    List<OrderInfo>? orders,
    OrderDetail? orderDetail,
    int? totalLikes,
    bool? isLoading,
    String? error,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      orderDetail: orderDetail ?? this.orderDetail,
      totalLikes: totalLikes ?? this.totalLikes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
