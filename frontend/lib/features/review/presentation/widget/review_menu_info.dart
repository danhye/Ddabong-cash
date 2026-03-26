import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/order/data/repository/order_repository.dart';
import 'package:flutter_application_1/app/theme.dart';

class ReviewMenuInfo extends StatefulWidget {
  final int? orderId;
  final bool fullList;

  const ReviewMenuInfo({
    super.key,
    required this.orderId,
    this.fullList = false,
  });

  @override
  State<ReviewMenuInfo> createState() => _ReviewMenuInfoState();
}

class _ReviewMenuInfoState extends State<ReviewMenuInfo> {
  final OrderRepository _orderRepository = OrderRepository();
  String _menuText = '주문 내역 로딩 중...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchOrderInfo();
  }

  Future<void> _fetchOrderInfo() async {
    if (widget.orderId == null) {
      setState(() {
        _menuText = '주문 내역 정보 없음';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final orderData = await _orderRepository.getOrderDetail(widget.orderId!);
    
    if (mounted) {
      final List<dynamic>? orderItems = orderData?['orderItems'] ?? orderData?['menus'];
      if (orderItems != null && orderItems.isNotEmpty) {
        if (widget.fullList) {
          // "Menu A, Menu B, Menu C"
          _menuText = orderItems.map((m) => m['menuName'] ?? '').join(', ');
        } else {
          // "Menu A 외 X건"
          final firstName = orderItems[0]['menuName'] ?? '';
          _menuText = orderItems.length > 1 ? '$firstName 외 ${orderItems.length - 1}건' : firstName;
        }
      } else {
        _menuText = '주문 내역 정보 없음';
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _menuText,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: widget.fullList ? 13 : 12,
        overflow: TextOverflow.ellipsis,
      ),
      maxLines: widget.fullList ? 3 : 1,
    );
  }
}
