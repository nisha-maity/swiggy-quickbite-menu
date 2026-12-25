
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'auth_gate.dart';

import 'data/menu_loader.dart';
import 'models/restaurant.dart';
import 'models/dish.dart';

import 'providers/cart_provider.dart';
import 'providers/favourite_provider.dart';
import 'providers/order_provider.dart';

import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const QuickBiteApp());
}

class QuickBiteApp extends StatefulWidget {
  const QuickBiteApp({super.key});

  @override
  State<QuickBiteApp> createState() => _QuickBiteAppState();
}

class _QuickBiteAppState extends State<QuickBiteApp> {
  late Future<Map<String, dynamic>> menuFuture;

  @override
  void initState() {
    super.initState();
    menuFuture = MenuLoader.loadMenu();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CartProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavouriteProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Swiggy QuickBite',

        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
          ),
          scaffoldBackgroundColor: const Color(0xFFFFFBF7),
        ),

        routes: {
          '/cart': (context) => const CartScreen(),
          '/register': (context) => const RegisterScreen(),
        },

        home: FutureBuilder<Map<String, dynamic>>(
          future: menuFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const SplashScreen();
            }

            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Unable to load menu: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            final restaurants =
                snapshot.data!['restaurants'] as List<Restaurant>;

            final dishes =
                snapshot.data!['dishes'] as List<Dish>;

            return AuthGate(
              restaurants: restaurants,
              dishes: dishes,
              authenticatedChild: HomeScreen(
                restaurants: restaurants,
                dishes: dishes,
              ),
              unauthenticatedChild: const LoginScreen(),
            );
          },
        ),
      ),
    );
  }
}
