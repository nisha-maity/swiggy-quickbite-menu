
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'screens/splash_screen.dart';
import 'models/restaurant.dart';
import 'models/dish.dart';

import 'providers/cart_provider.dart';
import 'providers/favourite_provider.dart';
import 'providers/order_provider.dart';

class AuthGate extends StatelessWidget {
  final Widget authenticatedChild;
  final Widget unauthenticatedChild;
  final List<Restaurant> restaurants;
  final List<Dish> dishes;

  const AuthGate({
    super.key,
    required this.authenticatedChild,
    required this.unauthenticatedChild,
    required this.restaurants,
    required this.dishes,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Authentication error: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return unauthenticatedChild;
        }

        return _UserDataLoader(
          key: ValueKey(user.uid),
          userId: user.uid,
          restaurants: restaurants,
          dishes: dishes,
          child: authenticatedChild,
        );
      },
    );
  }
}

class _UserDataLoader extends StatefulWidget {
  final String userId;
  final List<Restaurant> restaurants;
  final List<Dish> dishes;
  final Widget child;

  const _UserDataLoader({
    super.key,
    required this.userId,
    required this.restaurants,
    required this.dishes,
    required this.child,
  });

  @override
  State<_UserDataLoader> createState() => _UserDataLoaderState();
}

class _UserDataLoaderState extends State<_UserDataLoader> {
  late Future<void> _restoreFuture;

  @override
  void initState() {
    super.initState();
    _restoreFuture = _restoreUserData();
  }

  Future<void> _restoreUserData() async {
    final cartProvider = Provider.of<CartProvider>(
      context,
      listen: false,
    );

    final favouriteProvider = Provider.of<FavouriteProvider>(
      context,
      listen: false,
    );

    final orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );

    await Future.wait([
      cartProvider.loadCart(
        userId: widget.userId,
        restaurants: widget.restaurants,
        dishes: widget.dishes,
      ),
      favouriteProvider.loadFavourites(
        userId: widget.userId,
      ),
      orderProvider.loadOrders(
        userId: widget.userId,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _restoreFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFFFFFBF7),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to restore your account data.\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        return widget.child;
      },
    );
  }
}
