
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/restaurant.dart';
import '../models/dish.dart';
import '../providers/cart_provider.dart';

class RestaurantMenuScreen extends StatefulWidget {
  final Restaurant restaurant;
  final List<Dish> dishes;

  const RestaurantMenuScreen({
    super.key,
    required this.restaurant,
    required this.dishes,
  });

  @override
  State<RestaurantMenuScreen> createState() =>
      _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  Future<void> addDish(Dish dish) async {
    final cart = Provider.of<CartProvider>(context, listen: false);

    if (cart.canAddFrom(widget.restaurant)) {
      cart.addDish(widget.restaurant, dish);
      return;
    }

    final shouldReplace = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Replace Cart?'),
          content: Text(
            'Your cart contains items from '
            '${cart.restaurant!.name}. '
            'Do you want to clear your cart and add items from '
            '${widget.restaurant.name} instead?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('No, keep it'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFC8019),
                foregroundColor: Colors.white,
              ),
              child: const Text('Yes, replace'),
            ),
          ],
        );
      },
    );

    if (shouldReplace == true && mounted) {
      cart.replaceCartAndAdd(widget.restaurant, dish);
    }
  }

  void removeDish(Dish dish) {
    Provider.of<CartProvider>(context, listen: false)
        .decreaseQuantity(dish.id);
  }

  void showDishDetails(Dish dish) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  dish.image,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 190,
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
              const SizedBox(height: 16),
              Text(
                dish.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${dish.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFC8019),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                dish.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(sheetContext);
                    await addDish(dish);
                  },
                  child: const Text('Add to order'),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final isCurrentRestaurant =
            cart.restaurant?.id == widget.restaurant.id;

        final currentItemCount =
            isCurrentRestaurant ? cart.itemCount : 0;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: Colors.white,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    widget.restaurant.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.shade50,
                        child: const Icon(
                          Icons.restaurant,
                          size: 70,
                          color: Color(0xFFFC8019),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.restaurant.name,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.restaurant.cuisines.join(' • '),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.green,
                            size: 19,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.restaurant.rating.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 18),
                          const Icon(
                            Icons.access_time,
                            color: Colors.grey,
                            size: 18,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${widget.restaurant.deliveryTime} mins',
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Text(
                        'Recommended for you',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (widget.dishes.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('No dishes available'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final dish = widget.dishes[index];

                        final quantity = isCurrentRestaurant
                            ? cart.items[dish.id]?.quantity ?? 0
                            : 0;

                        return DishCard(
                          dish: dish,
                          quantity: quantity,
                          onAdd: () => addDish(dish),
                          onRemove: () => removeDish(dish),
                          onDetails: () => showDishDetails(dish),
                        );
                      },
                      childCount: widget.dishes.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 30),
              ),
            ],
          ),
          bottomNavigationBar: currentItemCount == 0
              ? null
              : Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$currentItemCount items added',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/cart');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF168A45),
                            foregroundColor: Colors.white,
                          ),
                          child: const Row(
                            children: [
                              Text('View Cart'),
                              SizedBox(width: 6),
                              Icon(Icons.shopping_cart, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class DishCard extends StatelessWidget {
  final Dish dish;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onDetails;

  const DishCard({
    super.key,
    required this.dish,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onDetails,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.only(bottom: 18),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFEAEAEA),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.square,
                        size: 15,
                        color: dish.isVeg ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 6),
                      if (dish.isBestseller)
                        const Text(
                          'BESTSELLER',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFFB8860B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Text(
                    dish.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${dish.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    dish.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 112,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      dish.image,
                      height: 95,
                      width: 112,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 95,
                          width: 112,
                          color: Colors.orange.shade50,
                          child: const Icon(
                            Icons.fastfood,
                            size: 35,
                            color: Color(0xFFFC8019),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (quantity == 0)
                    SizedBox(
                      width: 95,
                      height: 36,
                      child: OutlinedButton(
                        onPressed: onAdd,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF168A45),
                          side: const BorderSide(
                            color: Color(0xFF168A45),
                          ),
                        ),
                        child: const Text(
                          'ADD',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 36,
                      width: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFF168A45),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            onPressed: onRemove,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.remove,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                          Text(
                            '$quantity',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: quantity >= 10 ? null : onAdd,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ],
                      ),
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
