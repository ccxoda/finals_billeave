import 'package:material_ui/material_ui.dart';

/// database stores icon as a text key, which is mapped to an icon here
const Map<String, IconData> categoryIcons = {
  'home': Icons.home_rounded,
  'bolt': Icons.bolt,
  'water_drop': Icons.water_drop,
  'wifi': Icons.wifi,
  'phone_android': Icons.phone_android,
  'shopping_cart': Icons.shopping_cart,
  'directions_bus': Icons.directions_bus,
  'shield': Icons.shield,
  'subscriptions': Icons.subscriptions,
  'receipt': Icons.receipt_long,

  // extra choices for custom categories
  'school': Icons.school,
  'health': Icons.local_hospital,
  'restaurant': Icons.restaurant,
  'fitness': Icons.fitness_center,
  'pets': Icons.pets,
  'credit_card': Icons.credit_card,
  'car': Icons.directions_car,
  'flight': Icons.flight,
};

/// Falls back to a receipt icon if the key is unknown.
IconData iconForKey(String key) => categoryIcons[key] ?? Icons.receipt_long;
