import 'package:flutter/material.dart';

const Map<String, IconData> _icons = {
  'animal': Icons.egg_outlined,
  'back': Icons.arrow_back,
  'bank': Icons.account_balance_outlined,
  'basket': Icons.shopping_basket_outlined,
  'box': Icons.inventory_2_outlined,
  'cash': Icons.payments_outlined,
  'chair': Icons.chair_outlined,
  'cosmetic': Icons.spa_outlined,
  'cut': Icons.print_outlined,
  'delivery': Icons.local_shipping_outlined,
  'drink': Icons.local_drink_outlined,
  'food': Icons.restaurant_outlined,
  'hair': Icons.content_cut,
  'health': Icons.medical_services_outlined,
  'home': Icons.home_outlined,
  'list': Icons.format_list_bulleted,
  'make': Icons.blender_outlined,
  'members': Icons.group_add_outlined,
  'mobile': Icons.phone_android_outlined,
  'more': Icons.more_horiz,
  'order': Icons.assignment_outlined,
  'people': Icons.people_outline,
  'phone': Icons.wifi_outlined,
  'place': Icons.place_outlined,
  'plant': Icons.agriculture_outlined,
  'power': Icons.bolt_outlined,
  'receipt': Icons.receipt_long_outlined,
  'rental': Icons.event_repeat_outlined,
  'repair': Icons.build_outlined,
  'savings': Icons.savings_outlined,
  'school': Icons.school_outlined,
  'sell': Icons.sell_outlined,
  'sewing': Icons.checkroom_outlined,
  'shoe': Icons.shopping_bag_outlined,
  'star': Icons.star_outline,
  'store': Icons.storefront_outlined,
  'task': Icons.check_circle_outline,
  'transport': Icons.two_wheeler_outlined,
  'visit': Icons.event_outlined,
  'wood': Icons.handyman_outlined,
};

/// Icons a person can give to a section of their own.
const List<String> pickableIcons = [
  'list', 'star', 'store', 'box', 'people', 'home', 'transport', 'animal', 'plant', 'food', 'repair', 'school', //
];

IconData iconOf(String name) => _icons[name] ?? Icons.storefront_outlined;
