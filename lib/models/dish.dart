
class Dish {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String image;
  final double price;
  final bool isVeg;
  final bool isBestseller;

  Dish({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.isVeg,
    required this.isBestseller,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json['id'],
      restaurantId: json['restaurantId'],
      name: json['name'],
      description: json['description'],
      image: json['image'],
      price: (json['price'] as num).toDouble(),
      isVeg: json['isVeg'],
      isBestseller: json['isBestseller'],
    );
  }
}
