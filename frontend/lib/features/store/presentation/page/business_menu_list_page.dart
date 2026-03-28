import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/theme.dart';
import '../provider/store_provider.dart';
import '../../data/model/store_model.dart';
import 'business_menu_edit_page.dart';
import 'package:intl/intl.dart';

class BusinessMenuListPage extends StatefulWidget {
  final int storeId;
  final String storeName;

  const BusinessMenuListPage({
    super.key,
    required this.storeId,
    required this.storeName,
  });

  @override
  State<BusinessMenuListPage> createState() => _BusinessMenuListPageState();
}

class _BusinessMenuListPageState extends State<BusinessMenuListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().fetchBusinessStoreMenus(widget.storeId);
    });
  }

  final currencyFormat = NumberFormat.currency(locale: 'ko_KR', symbol: '₩');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.storeName} 메뉴 관리'),
      ),
      body: Consumer<StoreProvider>(
        builder: (context, provider, child) {
          if (provider.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final menus = provider.state.menus;

          if (menus.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await provider.fetchBusinessStoreMenus(widget.storeId);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: menus.length,
              itemBuilder: (context, index) {
                return _buildMenuCard(context, menus[index]);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BusinessMenuEditPage(storeId: widget.storeId),
            ),
          );

          if (result == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('메뉴가 등록되었습니다.'),
                backgroundColor: AppColors.reward,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                margin: const EdgeInsets.all(20),
              ),
            );
          }
        },
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('메뉴 등록'),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, MenuInfo menu) {
    final bool isSale = menu.menuStatus == 'SALE';
    final bool isSoldOut = menu.menuStatus == 'SOLDOUT';
    final bool isStop = menu.menuStatus == 'STOP';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: menu.menuImage != null && menu.menuImage!.isNotEmpty
                      ? Image.network(
                          menu.menuImage!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                        )
                      : _buildPlaceholder(),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildStatusBadge(menu.menuStatus),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BusinessMenuEditPage(
                                    storeId: widget.storeId,
                                    menu: menu,
                                  ),
                                ),
                              );

                              if (result == true && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('메뉴 정보가 수정되었습니다.'),
                                    backgroundColor: AppColors.reward,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    margin: const EdgeInsets.all(20),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      Text(
                        menu.menuName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currencyFormat.format(menu.price),
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'SALE',
                    label: Text('판매중', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.check_circle_outline, size: 16),
                  ),
                  ButtonSegment<String>(
                    value: 'SOLDOUT',
                    label: Text('품절', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.block_flipped, size: 16),
                  ),
                  ButtonSegment<String>(
                    value: 'STOP',
                    label: Text('비활성', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.visibility_off_outlined, size: 16),
                  ),
                ],
                selected: {menu.menuStatus},
                onSelectionChanged: (Set<String> newSelection) {
                  context.read<StoreProvider>().updateMenuStatus(widget.storeId, menu.menuId, newSelection.first);
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.brand,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: Colors.grey,
                  side: BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  visualDensity: VisualDensity.compact,
                ),
                showSelectedIcon: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'SALE':
        color = AppColors.reward;
        text = '판매중';
        break;
      case 'SOLDOUT':
        color = AppColors.danger;
        text = '품절';
        break;
      default:
        color = Colors.grey;
        text = '숨김';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusButton(BuildContext context, MenuInfo menu, String label, String status, bool isActive) {
    return TextButton(
      onPressed: isActive
          ? null
          : () {
              context.read<StoreProvider>().updateMenuStatus(widget.storeId, menu.menuId, status);
            },
      style: TextButton.styleFrom(
        foregroundColor: isActive ? AppColors.brand : Colors.grey,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.grey[100],
      child: Icon(Icons.restaurant_rounded, color: Colors.grey[300]),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            '등록된 메뉴가 없습니다',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text(
            '우측 하단의 버튼을 눌러 메뉴를 추가해보세요!',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
