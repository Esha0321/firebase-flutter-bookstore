import 'package:get/get.dart';

class CartController extends GetxController {
  var cartItems = <Map<String, dynamic>>[].obs;

  // ✅ Add to Cart
  void addToCart(Map<String, dynamic> product) {
    final index = cartItems.indexWhere((item) => item['id'] == product['id']);

    if (index != -1) {
      final updatedItem = Map<String, dynamic>.from(cartItems[index]);
      updatedItem['quantity'] = (updatedItem['quantity'] ?? 1) + 1;
      cartItems[index] = updatedItem;
    } else {
      cartItems.add({
        'id': product['id'],
        'prodname': product['prodname'],
        'prodprice': product['prodprice'],
        'image_url': product['image_url'],
        'quantity': 1,
      });
    }
  }

  // ✅ Remove from Cart
  void removeFromCart(String id) {
    final index = cartItems.indexWhere((item) => item['id'] == id);

    if (index != -1) {
      final currentItem = Map<String, dynamic>.from(cartItems[index]);
      final quantity = currentItem['quantity'] ?? 1;

      if (quantity > 1) {
        currentItem['quantity'] = quantity - 1;
        cartItems[index] = currentItem;
      } else {
        cartItems.removeAt(index);
      }
    }
  }

  // ✅ Clear full cart
  void clearCart() {
    cartItems.clear();
  }

int get totalQuantity => cartItems.fold<int>(
  0,
  (sum, item) => sum + (item['quantity'] as int? ?? 0),
);

  // ✅ Get total price
  double get totalAmount => cartItems.fold<double>(
        0.0,
        (sum, item) {
          final price = double.tryParse(item['prodprice'].toString()) ?? 0.0;
          final quantity = item['quantity'] ?? 0;
          return sum + (price * quantity);
        },
      );
}
