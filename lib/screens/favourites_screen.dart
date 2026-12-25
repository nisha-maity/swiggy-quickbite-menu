
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/restaurant.dart';
import '../models/dish.dart';
import '../providers/favourite_provider.dart';
import 'menu_screen.dart';

class FavouriteScreen extends StatelessWidget {
  final List<Restaurant> restaurants;
  final List<Dish> dishes;

  const FavouriteScreen({
    super.key,
    required this.restaurants,
    required this.dishes,
  });

  void openRestaurant(BuildContext context, Restaurant restaurant) {
    final restaurantDishes = dishes
        .where((dish) => dish.restaurantId == restaurant.id)
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantMenuScreen(
          restaurant: restaurant,
          dishes: restaurantDishes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: const Text(
          'My Favourites',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: Consumer<FavouriteProvider>(
        builder: (context, favourites, child) {
          final favouriteRestaurants = favourites.favouriteIds
              .map(
                (id) => restaurants.firstWhere(
                  (restaurant) => restaurant.id == id,
                  orElse: () => Restaurant(
                    id: '',
                    name: '',
                    image: '',
                    cuisines: [],
                    rating: 0,
                    deliveryTime: 0,
                    deliveryFee: 0,
                  ),
                ),
              )
              .where((restaurant) => restaurant.id.isNotEmpty)
              .toList();

          if (favouriteRestaurants.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 85,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No favourites yet!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the heart on a restaurant to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC8019),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Explore Restaurants'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favouriteRestaurants.length,
            itemBuilder: (context, index) {
              final restaurant = favouriteRestaurants[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        InkWell(
                          onTap: () => openRestaurant(context, restaurant),
                          child: Image.network(
                            restaurant.image,
                            height: 165,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 165,
                                color: Colors.orange.shade50,
                                child: const Icon(
                                  Icons.restaurant,
                                  size: 55,
                                  color: Color(0xFFFC8019),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              tooltip: 'Remove from favourites',
                              onPressed: () {
                                favourites.removeFavourite(restaurant.id);
                              },
                              icon: const Icon(
                                Icons.favorite,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => openRestaurant(context, restaurant),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              restaurant.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              restaurant.cuisines.join(' • '),
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.green,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(restaurant.rating.toString()),
                                const SizedBox(width: 16),
                                const Icon(
                                  Icons.access_time,
                                  color: Colors.grey,
                                  size: 17,
                                ),
                                const SizedBox(width: 4),
                                Text('${restaurant.deliveryTime} mins'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
