class CartItem {
  final int menuId;
  final String menuName;
  final int price;
  final int storeId;
  final String storeName;
  int quantity;

  CartItem({
    required this.menuId,
    required this.menuName,
    required this.price,
    required this.storeId,
    required this.storeName,
    this.quantity = 1,
  });

  int get totalAmount => price * quantity;
}
