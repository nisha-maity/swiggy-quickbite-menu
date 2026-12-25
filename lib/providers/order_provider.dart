
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cart_provider.dart';

class OrderItem {
  final String dishName;
  final String dishImage;
  final double price;
  final int quantity;

  OrderItem({
    required this.dishName,
    required this.dishImage,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  Map<String, dynamic> toJson() => {
        'dishName': dishName,
        'dishImage': dishImage,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      dishName: json['dishName'] as String,
      dishImage: json['dishImage'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }
}

class OrderRecord {
  final String orderId;
  final String restaurantName;
  final DateTime orderDate;
  final List<OrderItem> items;
  final double itemTotal;
  final double deliveryFee;
  final double gst;
  final double grandTotal;

  OrderRecord({
    required this.orderId,
    required this.restaurantName,
    required this.orderDate,
    required this.items,
    required this.itemTotal,
    required this.deliveryFee,
    required this.gst,
    required this.grandTotal,
  });

  int get itemCount =>
      items.fold(0, (total, item) => total + item.quantity);

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'restaurantName': restaurantName,
        'orderDate': orderDate.toIso8601String(),
        'items': items.map((item) => item.toJson()).toList(),
        'itemTotal': itemTotal,
        'deliveryFee': deliveryFee,
        'gst': gst,
        'grandTotal': grandTotal,
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    return OrderRecord(
      orderId: json['orderId'] as String,
      restaurantName: json['restaurantName'] as String,
      orderDate: DateTime.parse(json['orderDate'] as String),
      items: (json['items'] as List)
          .map(
            (item) => OrderItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      itemTotal: (json['itemTotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      gst: (json['gst'] as num).toDouble(),
      grandTotal: (json['grandTotal'] as num).toDouble(),
    );
  }
}

class OrderProvider extends ChangeNotifier {
  String? _userId;

  final List<OrderRecord> _orders = [];

  String _storageKey(String userId) =>
      'quickbite_order_history_$userId';

  List<OrderRecord> get orders => List.unmodifiable(_orders);

  bool get isEmpty => _orders.isEmpty;

  Future<void> loadOrders({
    required String userId,
  }) async {
    _userId = userId;

    // Clear the previous account's orders from memory.
    _orders.clear();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    // Ignore outdated restoration if the account changes.
    if (_userId != userId) return;

    final savedOrders = prefs.getString(_storageKey(userId));

    if (savedOrders == null) return;

    try {
      final decoded = jsonDecode(savedOrders) as List;

      final restoredOrders = decoded.map(
        (order) => OrderRecord.fromJson(
          Map<String, dynamic>.from(order as Map),
        ),
      ).toList();

      if (_userId != userId) return;

      _orders
        ..clear()
        ..addAll(restoredOrders);

      notifyListeners();
    } catch (_) {
      if (_userId != userId) return;

      _orders.clear();
      await prefs.remove(_storageKey(userId));
      notifyListeners();
    }
  }

  Future<void> _saveOrders() async {
    final userId = _userId;

    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();

    if (_userId != userId) return;

    final data = _orders.map((order) => order.toJson()).toList();

    await prefs.setString(
      _storageKey(userId),
      jsonEncode(data),
    );
  }

  Future<bool> placeOrder(CartProvider cart) async {
    if (_userId == null ||
        cart.isEmpty ||
        cart.restaurant == null) {
      return false;
    }

    final now = DateTime.now();

    final order = OrderRecord(
      orderId: 'QB${now.millisecondsSinceEpoch}',
      restaurantName: cart.restaurant!.name,
      orderDate: now,
      items: cart.items.values.map((entry) {
        return OrderItem(
          dishName: entry.dish.name,
          dishImage: entry.dish.image,
          price: entry.dish.price,
          quantity: entry.quantity,
        );
      }).toList(),
      itemTotal: cart.itemTotal,
      deliveryFee: cart.deliveryFee,
      gst: cart.gst,
      grandTotal: cart.grandTotal,
    );

    _orders.insert(0, order);

    try {
      await _saveOrders();
    } catch (_) {
      _orders.remove(order);
      return false;
    }

    cart.clearCart();
    notifyListeners();

    return true;
  }
}
