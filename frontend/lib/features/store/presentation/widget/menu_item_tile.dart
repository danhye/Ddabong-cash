import 'package:flutter/material.dart';

import '../../../../shared/widgets/common_button.dart';

class MenuItemTile extends StatelessWidget {
  const MenuItemTile({
    super.key,
    required this.name,
    required this.description,
    required this.price,
    this.isSoldOut = false,
    this.onAdd,
    this.imageUrl,
  });

  final String name;
  final String description;
  final String price;
  final bool isSoldOut;
  final VoidCallback? onAdd;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Opacity(
        opacity: isSoldOut ? 0.6 : 1.0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: imageUrl != null && imageUrl!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            imageUrl!.startsWith('http')
                                ? imageUrl!
                                : 'https://j14a108.p.ssafy.io$imageUrl',
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.fastfood_rounded, color: Colors.black26, size: 32),
                          ),
                        )
                      : const Icon(Icons.fastfood_rounded, color: Colors.black26, size: 32),
                ),
                if (isSoldOut)
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text(
                        '품절',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(description, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 8),
                  Text(
                    isSoldOut ? '일시 품절' : price,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isSoldOut ? Colors.red[400] : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: isSoldOut ? null : onAdd,
              icon: Icon(
                isSoldOut ? Icons.block_flipped : Icons.shopping_cart_outlined,
                color: isSoldOut ? Colors.grey : Colors.black87,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.grey[100],
                shape: const CircleBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
