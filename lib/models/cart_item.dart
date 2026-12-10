
class CartItem {
  final String showId;
  final String title;
  final double unitPrice;
  int quantity;

  CartItem({
    required this.showId,
    required this.title,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get subtotal => unitPrice * quantity;
}
