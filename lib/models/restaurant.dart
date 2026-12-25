
class Restaurant {
  final String id;
  final String name;
  final String image;
  final List<String> cuisines;
  final double rating;
  final int deliveryTime;
  final double deliveryFee;

  Restaurant({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisines,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryFee,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      image: json['image'],
      cuisines: List<String>.from(json['cuisines']),
      rating: (json['rating'] as num).toDouble(),
      deliveryTime: json['deliveryTime'],
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
    );
  }
}
