
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swiggy_quickbite/data/menu_loader.dart';
import 'package:swiggy_quickbite/models/dish.dart';
import 'package:swiggy_quickbite/models/restaurant.dart';
import 'package:swiggy_quickbite/providers/cart_provider.dart';
import 'package:swiggy_quickbite/providers/favourite_provider.dart';
import 'package:swiggy_quickbite/providers/order_provider.dart';
import 'package:swiggy_quickbite/screens/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('QuickBite home screen loads', (WidgetTester tester) async {
    final menuData = await MenuLoader.loadMenu();

    final restaurants = menuData['restaurants'] as List<Restaurant>;
    final dishes = menuData['dishes'] as List<Dish>;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => FavouriteProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: MaterialApp(
          home: HomeScreen(
            restaurants: restaurants,
            dishes: dishes,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
    );

    expect(find.text('Hungry?'), findsOneWidget);
    expect(find.text('Popular Restaurants'), findsOneWidget);
  });
}
