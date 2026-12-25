
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavouriteProvider extends ChangeNotifier {
  String? _userId;

  List<String> _favouriteIds = [];

  String _storageKey(String userId) =>
      'favourite_restaurants_$userId';

  List<String> get favouriteIds =>
      List.unmodifiable(_favouriteIds);

  bool isFavourite(String restaurantId) {
    return _favouriteIds.contains(restaurantId);
  }

  Future<void> loadFavourites({
    required String userId,
  }) async {
    _userId = userId;

    // Clear the previous account's favourites from memory.
    _favouriteIds = [];
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    // Ignore outdated restoration if the account changes.
    if (_userId != userId) return;

    _favouriteIds =
        prefs.getStringList(_storageKey(userId)) ?? [];

    notifyListeners();
  }

  Future<void> toggleFavourite(String restaurantId) async {
    if (_userId == null) return;

    if (_favouriteIds.contains(restaurantId)) {
      _favouriteIds.remove(restaurantId);
    } else {
      // Insert newest favourites at the beginning.
      _favouriteIds.insert(0, restaurantId);
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    if (_userId == null) return;

    await prefs.setStringList(
      _storageKey(_userId!),
      _favouriteIds,
    );
  }

  Future<void> removeFavourite(String restaurantId) async {
    if (_userId == null) return;

    _favouriteIds.remove(restaurantId);

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    if (_userId == null) return;

    await prefs.setStringList(
      _storageKey(_userId!),
      _favouriteIds,
    );
  }
}
