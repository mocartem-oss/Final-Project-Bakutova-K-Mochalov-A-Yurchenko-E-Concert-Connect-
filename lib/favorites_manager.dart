class FavoritesManager {
  static List<String> favorites = [];

  static void toggleFavorite(String item) {
    if (favorites.contains(item)) {
      favorites.remove(item);
    } else {
      favorites.add(item);
    }
  }

  static bool isFavorite(String item) {
    return favorites.contains(item);
  }
}