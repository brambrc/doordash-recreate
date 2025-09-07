import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../services/mock_data_service.dart';

class RestaurantProvider extends ChangeNotifier {
  List<Restaurant> _restaurants = [];
  List<Restaurant> _filteredRestaurants = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;
  
  // Filters
  double _minRating = 0.0;
  double _maxDeliveryFee = double.infinity;
  int _maxDeliveryTime = 120; // minutes
  List<String> _selectedCuisines = [];
  bool _freeDeliveryOnly = false;
  bool _promotionsOnly = false;

  // Getters
  List<Restaurant> get restaurants => _filteredRestaurants;
  List<Restaurant> get allRestaurants => _restaurants;
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Filter getters
  double get minRating => _minRating;
  double get maxDeliveryFee => _maxDeliveryFee;
  int get maxDeliveryTime => _maxDeliveryTime;
  List<String> get selectedCuisines => _selectedCuisines;
  bool get freeDeliveryOnly => _freeDeliveryOnly;
  bool get promotionsOnly => _promotionsOnly;

  List<Restaurant> get featuredRestaurants {
    return _restaurants.where((restaurant) => restaurant.isFeatured).toList();
  }

  List<Restaurant> get nearbyRestaurants {
    // In a real app, this would be sorted by distance
    return _restaurants.take(5).toList();
  }

  List<Restaurant> get promotionalRestaurants {
    return _restaurants.where((restaurant) => restaurant.hasPromo).toList();
  }

  RestaurantProvider() {
    loadRestaurants();
  }

  Future<void> loadRestaurants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate network delay
      await Future.delayed(Duration(milliseconds: 500));
      
      _restaurants = MockDataService.getRestaurants();
      _categories = MockDataService.getFoodCategories();
      _filteredRestaurants = List.from(_restaurants);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load restaurants: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setMinRating(double rating) {
    _minRating = rating;
    _applyFilters();
    notifyListeners();
  }

  void setMaxDeliveryFee(double fee) {
    _maxDeliveryFee = fee;
    _applyFilters();
    notifyListeners();
  }

  void setMaxDeliveryTime(int time) {
    _maxDeliveryTime = time;
    _applyFilters();
    notifyListeners();
  }

  void toggleCuisine(String cuisine) {
    if (_selectedCuisines.contains(cuisine)) {
      _selectedCuisines.remove(cuisine);
    } else {
      _selectedCuisines.add(cuisine);
    }
    _applyFilters();
    notifyListeners();
  }

  void setFreeDeliveryOnly(bool value) {
    _freeDeliveryOnly = value;
    _applyFilters();
    notifyListeners();
  }

  void setPromotionsOnly(bool value) {
    _promotionsOnly = value;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _minRating = 0.0;
    _maxDeliveryFee = double.infinity;
    _maxDeliveryTime = 120;
    _selectedCuisines.clear();
    _freeDeliveryOnly = false;
    _promotionsOnly = false;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredRestaurants = _restaurants.where((restaurant) {
      // Category filter
      if (_selectedCategory != 'All' && 
          !restaurant.categories.contains(_selectedCategory)) {
        return false;
      }

      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!restaurant.name.toLowerCase().contains(query) &&
            !restaurant.description.toLowerCase().contains(query) &&
            !restaurant.categories.any((cat) => cat.toLowerCase().contains(query))) {
          return false;
        }
      }

      // Rating filter
      if (restaurant.rating < _minRating) {
        return false;
      }

      // Delivery fee filter
      if (restaurant.deliveryFee > _maxDeliveryFee) {
        return false;
      }

      // Delivery time filter
      if (restaurant.deliveryTime > _maxDeliveryTime) {
        return false;
      }

      // Cuisine filter
      if (_selectedCuisines.isNotEmpty) {
        if (!_selectedCuisines.any((cuisine) => 
            restaurant.categories.contains(cuisine))) {
          return false;
        }
      }

      // Free delivery filter
      if (_freeDeliveryOnly && restaurant.deliveryFee > 0) {
        return false;
      }

      // Promotions filter
      if (_promotionsOnly && !restaurant.hasPromo) {
        return false;
      }

      return true;
    }).toList();
  }

  Restaurant? getRestaurantById(String id) {
    try {
      return _restaurants.firstWhere((restaurant) => restaurant.id == id);
    } catch (e) {
      return null;
    }
  }

  List<FoodItem> getMenuByCategory(String restaurantId, String category) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return [];
    
    if (category == 'All') {
      return restaurant.menu;
    }
    
    return restaurant.menu.where((item) => item.category == category).toList();
  }

  List<String> getMenuCategories(String restaurantId) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return [];
    
    final categories = restaurant.menu
        .map((item) => item.category)
        .toSet()
        .toList();
    categories.insert(0, 'All');
    return categories;
  }

  List<FoodItem> getPopularItems(String restaurantId) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return [];
    
    return restaurant.menu
        .where((item) => restaurant.popularItems.contains(item.id))
        .toList();
  }

  List<FoodItem> searchMenuItems(String restaurantId, String query) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return [];
    
    final lowerQuery = query.toLowerCase();
    return restaurant.menu.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
             item.description.toLowerCase().contains(lowerQuery) ||
             item.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  // Sort restaurants by different criteria
  void sortByRating() {
    _filteredRestaurants.sort((a, b) => b.rating.compareTo(a.rating));
    notifyListeners();
  }

  void sortByDeliveryTime() {
    _filteredRestaurants.sort((a, b) => a.deliveryTime.compareTo(b.deliveryTime));
    notifyListeners();
  }

  void sortByDeliveryFee() {
    _filteredRestaurants.sort((a, b) => a.deliveryFee.compareTo(b.deliveryFee));
    notifyListeners();
  }

  void sortByDistance() {
    // In a real app, this would sort by actual distance
    // For now, we'll use a mock implementation
    _filteredRestaurants.shuffle();
    notifyListeners();
  }

  // Get restaurants by cuisine type
  List<Restaurant> getRestaurantsByCuisine(String cuisine) {
    return _restaurants.where((restaurant) => 
        restaurant.categories.contains(cuisine)).toList();
  }

  // Check if restaurant is open now
  bool isRestaurantOpen(String restaurantId) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return false;
    
    return restaurant.isOpen && restaurant.hours.isOpenAt(DateTime.now());
  }

  // Get estimated delivery time for a restaurant
  String getEstimatedDeliveryTime(String restaurantId) {
    final restaurant = getRestaurantById(restaurantId);
    if (restaurant == null) return 'Unknown';
    
    final now = DateTime.now();
    final estimatedTime = now.add(Duration(minutes: restaurant.deliveryTime + 5));
    final hour = estimatedTime.hour;
    final minute = estimatedTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    
    return '$displayHour:$minute $period';
  }

  Future<void> refresh() async {
    await loadRestaurants();
  }
}
