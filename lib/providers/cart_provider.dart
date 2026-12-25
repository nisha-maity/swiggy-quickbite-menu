
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dish.dart';
import '../models/restaurant.dart';

class CartEntry {
  final Dish dish;
  int quantity;

  CartEntry({
    required this.dish,
    this.quantity = 1,
  });
}

class CartProvider extends ChangeNotifier {
  String? _userId;

  final Map<String, CartEntry> _items = {};
  Restaurant? _restaurant;

  String _storageKey(String userId) =>
      'quickbite_cart_$userId';

  Map<String, CartEntry> get items => Map.unmodifiable(_items);

  Restaurant? get restaurant => _restaurant;

  int get itemCount {
    return _items.values.fold(
      0,
      (total, entry) => total + entry.quantity,
    );
  }

  double get itemTotal {
    return _items.values.fold(
      0,
      (total, entry) => total + entry.dish.price * entry.quantity,
    );
  }

  double get deliveryFee {
    if (_items.isEmpty) return 0;
    if (itemTotal < 199) return 40;
    if (itemTotal < 499) return 30;
    return 0;
  }

  double get gst {
    return (itemTotal * 0.05 * 100).round() / 100;
  }

  double get grandTotal {
    return itemTotal + deliveryFee + gst;
  }

  bool get isEmpty => _items.isEmpty;

  bool canAddFrom(Restaurant restaurant) {
    return _restaurant == null ||
        _restaurant!.id == restaurant.id;
  }

  Future<void> loadCart({
    required String userId,
    required List<Restaurant> restaurants,
    required List<Dish> dishes,
  }) async {
    _userId = userId;

    // Clear the previous user's cart from memory.
    _items.clear();
    _restaurant = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    // Ignore an outdated restore if the account has changed.
    if (_userId != userId) return;

    final key = _storageKey(userId);
    final savedCart = prefs.getString(key);

    if (savedCart == null) return;

    try {
      final data = jsonDecode(savedCart) as Map<String, dynamic>;

      final restaurantId = data['restaurantId'] as String?;
      final savedItems = data['items'] as List<dynamic>? ?? [];

      if (restaurantId == null) {
        await prefs.remove(key);
        return;
      }

      final matchingRestaurants = restaurants.where(
        (restaurant) => restaurant.id == restaurantId,
      );

      if (matchingRestaurants.isEmpty) {
        await prefs.remove(key);
        return;
      }

      final restoredRestaurant = matchingRestaurants.first;
      final restoredItems = <String, CartEntry>{};

      for (final savedItem in savedItems) {
        final item = Map<String, dynamic>.from(savedItem as Map);
        final dishId = item['dishId'] as String?;
        final quantity = item['quantity'] as int?;

        if (dishId == null || quantity == null) continue;

        final matchingDishes = dishes.where(
          (dish) =>
              dish.id == dishId &&
              dish.restaurantId == restaurantId,
        );

        if (matchingDishes.isEmpty) continue;

        final validQuantity = quantity.clamp(1, 10);

        restoredItems[dishId] = CartEntry(
          dish: matchingDishes.first,
          quantity: validQuantity,
        );
      }

      if (_userId != userId) return;

      _items
        ..clear()
        ..addAll(restoredItems);

      _restaurant = _items.isEmpty ? null : restoredRestaurant;

      if (_items.isEmpty) {
        await prefs.remove(key);
      }

      notifyListeners();
    } catch (_) {
      if (_userId != userId) return;

      await prefs.remove(key);
      _items.clear();
      _restaurant = null;
      notifyListeners();
    }
  }

  Future<void> _saveCart() async {
    final userId = _userId;

    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = _storageKey(userId);

    if (_items.isEmpty || _restaurant == null) {
      await prefs.remove(key);
      return;
    }

    final data = {
      'restaurantId': _restaurant!.id,
      'items': _items.values.map((entry) {
        return {
          'dishId': entry.dish.id,
          'quantity': entry.quantity,
        };
      }).toList(),
    };

    await prefs.setString(key, jsonEncode(data));
  }

  void addDish(Restaurant restaurant, Dish dish) {
    if (_userId == null || !canAddFrom(restaurant)) return;

    _restaurant = restaurant;

    if (_items.containsKey(dish.id)) {
      final entry = _items[dish.id]!;
      if (entry.quantity < 10) {
        entry.quantity++;
      }
    } else {
      _items[dish.id] = CartEntry(dish: dish);
    }

    notifyListeners();
    _saveCart();
  }

  void replaceCartAndAdd(Restaurant restaurant, Dish dish) {
    if (_userId == null) return;

    _items.clear();
    _restaurant = restaurant;
    _items[dish.id] = CartEntry(dish: dish);

    notifyListeners();
    _saveCart();
  }

  void increaseQuantity(String dishId) {
    if (_userId == null) return;

    final entry = _items[dishId];
    if (entry == null || entry.quantity >= 10) return;

    entry.quantity++;
    notifyListeners();
    _saveCart();
  }

  void decreaseQuantity(String dishId) {
    if (_userId == null) return;

    final entry = _items[dishId];
    if (entry == null) return;

    if (entry.quantity > 1) {
      entry.quantity--;
    } else {
      _items.remove(dishId);
    }

    if (_items.isEmpty) {
      _restaurant = null;
    }

    notifyListeners();
    _saveCart();
  }

  void removeDish(String dishId) {
    if (_userId == null) return;

    _items.remove(dishId);

    if (_items.isEmpty) {
      _restaurant = null;
    }

    notifyListeners();
    _saveCart();
  }

  void clearCart() {
    if (_userId == null) return;

    _items.clear();
    _restaurant = null;

    notifyListeners();
    _saveCart();
  }
}
