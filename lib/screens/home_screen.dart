
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/restaurant.dart';
import '../models/dish.dart';
import '../providers/favourite_provider.dart';
import '../providers/cart_provider.dart';
import 'menu_screen.dart';
import 'favourites_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final List<Restaurant> restaurants;
  final List<Dish> dishes;

  const HomeScreen({
    super.key,
    required this.restaurants,
    required this.dishes,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  bool _vegOnly = false;
  bool _nonVegOnly = false;
  bool _ratingOnly = false;

  bool get isSearching => _searchController.text.trim().isNotEmpty;

  List<Restaurant> get filteredRestaurants {
    return widget.restaurants.where((restaurant) {
      final restaurantDishes = widget.dishes.where(
        (dish) => dish.restaurantId == restaurant.id,
      );

      final matchesRating =
          !_ratingOnly || restaurant.rating >= 4.0;

      final hasVeg = restaurantDishes.any((dish) => dish.isVeg);
      final hasNonVeg = restaurantDishes.any((dish) => !dish.isVeg);

      final matchesFoodType =
          (!_vegOnly && !_nonVegOnly) ||
          (_vegOnly && hasVeg) ||
          (_nonVegOnly && hasNonVeg);

      return matchesRating && matchesFoodType;
    }).toList();
  }

  // Search dishes directly and show their restaurant names.
  List<Dish> get filteredDishes {
    final searchText = _searchController.text.trim().toLowerCase();

    if (searchText.isEmpty) return [];

    return widget.dishes.where((dish) {
      final restaurant = widget.restaurants.firstWhere(
        (item) => item.id == dish.restaurantId,
        orElse: () => widget.restaurants.first,
      );

      final matchesSearch =
          dish.name.toLowerCase().contains(searchText) ||
          dish.description.toLowerCase().contains(searchText) ||
          restaurant.name.toLowerCase().contains(searchText) ||
          restaurant.cuisines.any(
            (cuisine) => cuisine.toLowerCase().contains(searchText),
          );

      final matchesVeg =
          (!_vegOnly || dish.isVeg) &&
          (!_nonVegOnly || !dish.isVeg);

      final matchesRating =
          !_ratingOnly || restaurant.rating >= 4.0;

      return matchesSearch && matchesVeg && matchesRating;
    }).toList();
  }

  Restaurant? getRestaurantForDish(Dish dish) {
    for (final restaurant in widget.restaurants) {
      if (restaurant.id == dish.restaurantId) {
        return restaurant;
      }
    }
    return null;
  }

  void openRestaurant(Restaurant restaurant) {
    final restaurantDishes = widget.dishes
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

  void openFavourites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavouriteScreen(
          restaurants: widget.restaurants,
          dishes: widget.dishes,
        ),
      ),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final restaurants = filteredRestaurants;
    final dishes = filteredDishes;

    final Dish? bannerDish = widget.dishes.isEmpty
        ? null
        : widget.dishes.firstWhere(
            (dish) => dish.name.toLowerCase().contains('biryani'),
            orElse: () => widget.dishes.first,
          );

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: CustomScrollView(
        slivers: [
          // BRANDED HEADER - PRESERVED
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + 10,
                10,
                18,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF6B00),
                    Color(0xFFF04400),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 55,
                      height: 55,
                      child: Transform.scale(
                        scale: 1.8,
                        alignment: Alignment.topCenter,
                        child: Image.asset(
                          'assets/images/quickbite_logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const ColoredBox(
                              color: Colors.white,
                              child: Icon(
                                Icons.restaurant_menu,
                                color: Color(0xFFF4511E),
                                size: 32,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QuickBite',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Good food. Great mood.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Favourites',
                    onPressed: openFavourites,
                    icon: const Icon(
                      Icons.favorite_border,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  Consumer<CartProvider>(
                    builder: (context, cart, child) {
                      return IconButton(
                        tooltip: 'My Cart',
                        onPressed: () {
                          Navigator.pushNamed(context, '/cart');
                        },
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              color: Colors.white,
                              size: 25,
                            ),
                            if (cart.itemCount > 0)
                              Positioned(
                                right: -7,
                                top: -7,
                                child: CircleAvatar(
                                  radius: 9,
                                  backgroundColor: Colors.yellow,
                                  child: Text(
                                    '${cart.itemCount}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'My Profile',
                    onPressed: openProfile,
                    icon: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // HOME CONTENT
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Color(0xFFF4511E),
                        size: 25,
                      ),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DELIVERING TO',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            'Your Location',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Hungry?',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Find your favourite food.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // SEARCH FIELD
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search for restaurants or dishes...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: isSearching
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // FILTERS - ALL THREE IN ONE LINE
                  Row(
                    children: [
                      Expanded(
                        child: FilterChip(
                          label: const Text(
                            '🌿 Veg',
                            style: TextStyle(fontSize: 12),
                          ),
                          selected: _vegOnly,
                          onSelected: (value) {
                            setState(() {
                              _vegOnly = value;
                              if (value) _nonVegOnly = false;
                            });
                          },
                          selectedColor: const Color(0xFFFFE0CC),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FilterChip(
                          label: const Text(
                            '🍗 Non-Veg',
                            style: TextStyle(fontSize: 12),
                          ),
                          selected: _nonVegOnly,
                          onSelected: (value) {
                            setState(() {
                              _nonVegOnly = value;
                              if (value) _vegOnly = false;
                            });
                          },
                          selectedColor: const Color(0xFFFFE0CC),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FilterChip(
                          label: const Text(
                            '⭐ 4.0+',
                            style: TextStyle(fontSize: 12),
                          ),
                          selected: _ratingOnly,
                          onSelected: (value) {
                            setState(() {
                              _ratingOnly = value;
                            });
                          },
                          selectedColor: const Color(0xFFFFE0CC),
                          showCheckmark: false,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Show search results instead of the banner
                  // and restaurant list while searching.
                  if (!isSearching) ...[
                    const SizedBox(height: 22),

                    // PROMOTIONAL FOOD BANNER
                    if (bannerDish != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                bannerDish.image,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: const Color(0xFFFFE2C4),
                                  );
                                },
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFFFFE8C8)
                                          .withValues(alpha: 0.98),
                                      const Color(0xFFFFE8C8)
                                          .withValues(alpha: 0.78),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: SizedBox(
                                    width: 210,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Delicious Food',
                                            style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF642A13),
                                            ),
                                          ),
                                          const Text(
                                            'Delivered Fast!',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFF4511E),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          ElevatedButton(
                                            onPressed: () {
                                              if (widget.restaurants.isNotEmpty) {
                                                openRestaurant(
                                                  widget.restaurants.first,
                                                );
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFF4511E),
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 5,
                                              ),
                                            ),
                                            child: const Text('Order Now →'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                    const Text(
                      'Popular Restaurants',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Discover delicious food near you',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    const SizedBox(height: 22),
                    const Text(
                      'Matching Dishes',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${dishes.length} dish${dishes.length == 1 ? '' : 'es'} found',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),

          // SEARCH RESULTS: DISHES WITH RESTAURANT NAME
          if (isSearching)
            if (dishes.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No matching dishes found',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Try searching for another food item.',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final dish = dishes[index];
                      final restaurant = getRestaurantForDish(dish);

                      if (restaurant == null) {
                        return const SizedBox.shrink();
                      }

                      return DishSearchCard(
                        dish: dish,
                        restaurant: restaurant,
                        onTap: () => openRestaurant(restaurant),
                      );
                    },
                    childCount: dishes.length,
                  ),
                ),
              )
          // NORMAL RESTAURANT LIST
          else if (restaurants.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('No restaurants found'),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final restaurant = restaurants[index];

                    return RestaurantCard(
                      restaurant: restaurant,
                      onTap: () => openRestaurant(restaurant),
                    );
                  },
                  childCount: restaurants.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// SEARCH RESULT DISH CARD
class DishSearchCard extends StatelessWidget {
  final Dish dish;
  final Restaurant restaurant;
  final VoidCallback onTap;

  const DishSearchCard({
    super.key,
    required this.dish,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                dish.image,
                height: 105,
                width: 105,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 105,
                    width: 105,
                    color: Colors.orange.shade50,
                    child: const Icon(
                      Icons.fastfood,
                      size: 35,
                      color: Color(0xFFF4511E),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 11,
                        color: dish.isVeg ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          dish.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${dish.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFF4511E),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 15,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 15,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'View menu',
                        style: TextStyle(
                          color: Color(0xFFF4511E),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Color(0xFFF4511E),
                        size: 18,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// RESTAURANT CARD
class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavouriteProvider>(
      builder: (context, favourites, child) {
        final isFavourite = favourites.isFavourite(restaurant.id);

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: Image.network(
                        restaurant.image,
                        height: 175,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 175,
                            color: Colors.orange.shade50,
                            child: const Icon(
                              Icons.restaurant,
                              size: 55,
                              color: Color(0xFFF4511E),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          tooltip: isFavourite
                              ? 'Remove from favourites'
                              : 'Add to favourites',
                          onPressed: () {
                            favourites.toggleFavourite(restaurant.id);
                          },
                          icon: Icon(
                            isFavourite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavourite
                                ? Colors.red
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        restaurant.cuisines.join(' • '),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.green,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant.rating.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 15),
                          const Icon(
                            Icons.access_time,
                            size: 17,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text('${restaurant.deliveryTime} mins'),
                          const Spacer(),
                          Text(
                            restaurant.deliveryFee == 0
                                ? 'Free delivery'
                                : '₹${restaurant.deliveryFee.toStringAsFixed(0)} delivery',
                            style: const TextStyle(
                              color: Color(0xFFF4511E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


 