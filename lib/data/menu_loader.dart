
import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/restaurant.dart';
import '../models/dish.dart';

class MenuLoader {
  static Future<Map<String, dynamic>> loadMenu() async {
    try {
      final String response =
          await rootBundle.loadString('assets/menu.json');

      final Map<String, dynamic> data = json.decode(response);

      final List<Restaurant> restaurants =
          (data['restaurants'] as List)
              .map((item) => Restaurant.fromJson(item))
              .toList();

      final List<Dish> dishes = (data['dishes'] as List)
          .map((item) => Dish.fromJson(item))
          .toList();

      return {
        'restaurants': restaurants,
        'dishes': dishes,
      };
    } catch (e) {
      throw Exception('Failed to load menu data: $e');
    }
  }
}
