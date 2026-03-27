import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../provider/business_order_provider.dart';
import '../../data/model/business_order_model.dart';
import '../../../../app/theme.dart';

class BusinessOrderHistoryPage extends StatefulWidget {
  const BusinessOrderHistoryPage({super.key});

  @override
  State<BusinessOrderHistoryPage> createState() => _BusinessOrderHistoryPageState();
}

class _BusinessOrderHistoryPageState extends State<BusinessOrderHistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _statusList = ['CREATED', 'CONFIRMED', 'DELIVERED', 'CANCELLED'];
  final List<String> _tabLabels = ['신규', '진행중', '완료', '취소'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusList.length, vsync: this);
    _tabController.addListener(_handleTabSelection);
    
    // Initial fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchOrders();
    });
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      _fetchOrders();
    }
  }

  void _fetchOrders() {
    final status = _statusList[_tabController.index];
    context.read<BusinessOrderProvider>().fetchOrders(status: status);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: _tabLabels.map((label) => Tab(text: label)).toList(),
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).primaryColor,
        ),
        Expanded(
          child: Consumer<BusinessOrderProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (provider.error != null) {
                return Center(child: Text('오류 발생: ${provider.error}'));
              }

              if (provider.orders.isEmpty) {
                return const Center(child: Text('주문 내역이 없습니다.'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.orders.length,
                itemBuilder: (context, index) {
                  return _OrderCard(order: provider.orders[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final BusinessOrderSummary order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.simpleCurrency(locale: 'ko_KR', name: 'KRW', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '주문번호: ${order.orderId}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  DateFormat('MM-dd HH:mm').format(order.createdAt),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              '주문자: ${order.customerNickname}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            ...order.orderItems.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.menuName} x ${item.quantity}', style: const TextStyle(fontSize: 14)),
                  Text(currencyFormat.format(item.price * item.quantity), 
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            )),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('총 결제금액', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(
                  currencyFormat.format(order.orderAmount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18, 
                    color: Theme.of(context).primaryColor
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final provider = context.read<BusinessOrderProvider>();

    if (order.orderStatus == 'CREATED') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _handleCancel(context, provider),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.brand),
              child: const Text('주문 거절'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _handleConfirm(context, provider),
              child: const Text('주문 확정'),
            ),
          ),
        ],
      );
    } else if (order.orderStatus == 'CONFIRMED') {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _handleCancel(context, provider),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.brand),
              child: const Text('주문 취소'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _handleDeliver(context, provider),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: const Text('배달 완료'),
            ),
          ),
        ],
      );
    }
    
    return const SizedBox.shrink();
  }

  void _handleConfirm(BuildContext context, BusinessOrderProvider provider) async {
    final success = await provider.confirmOrder(order.orderId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('주문을 확정했습니다.')));
      provider.fetchOrders(status: 'CREATED');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('주문 확정에 실패했습니다.')));
    }
  }

  void _handleDeliver(BuildContext context, BusinessOrderProvider provider) async {
    final success = await provider.deliverOrder(order.orderId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('배달 완료 처리가 되었습니다.')));
      provider.fetchOrders(status: 'CONFIRMED');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('배달 완료 처리에 실패했습니다.')));
    }
  }

  void _handleCancel(BuildContext context, BusinessOrderProvider provider) async {
    final success = await provider.cancelOrder(order.orderId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('주문이 취소되었습니다.')));
      provider.fetchOrders(status: order.orderStatus);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('주문 취소에 실패했습니다.')));
    }
  }
}
