import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/app_colors.dart';
import '../providers/restaurant_provider.dart';
import '../models/restaurant.dart';
import '../services/mock_data_service.dart';
import '../widgets/shimmer_loading.dart';
import 'restaurant_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(),
            if (_showFilters) _buildFilters(),
            Expanded(child: _buildSearchResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [AppShadows.light],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search restaurants, cuisines, dishes...',
                      prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    onChanged: (value) {
                      context.read<RestaurantProvider>().setSearchQuery(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showFilters = !_showFilters;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _showFilters ? AppColors.primary : AppColors.surfaceGrey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.filter_list,
                    color: _showFilters ? AppColors.textWhite : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCategoryChips(),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: provider.categories.length,
            itemBuilder: (context, index) {
              final category = provider.categories[index];
              final isSelected = provider.selectedCategory == category;
              
              return Container(
                margin: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    provider.setCategory(category);
                  },
                  backgroundColor: AppColors.surfaceGrey,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.textWhite : AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide.none,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFilters() {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.backgroundGrey,
            border: Border(
              bottom: BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      provider.clearFilters();
                    },
                    child: const Text('Clear all'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildQuickFilters(provider),
              const SizedBox(height: 16),
              _buildRatingFilter(provider),
              const SizedBox(height: 16),
              _buildDeliveryTimeFilter(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickFilters(RestaurantProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Filters',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('Free Delivery'),
              selected: provider.freeDeliveryOnly,
              onSelected: (selected) {
                provider.setFreeDeliveryOnly(selected);
              },
            ),
            FilterChip(
              label: const Text('Promotions'),
              selected: provider.promotionsOnly,
              onSelected: (selected) {
                provider.setPromotionsOnly(selected);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingFilter(RestaurantProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minimum Rating: ${provider.minRating.toStringAsFixed(1)}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Slider(
          value: provider.minRating,
          min: 0.0,
          max: 5.0,
          divisions: 10,
          onChanged: (value) {
            provider.setMinRating(value);
          },
        ),
      ],
    );
  }

  Widget _buildDeliveryTimeFilter(RestaurantProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Max Delivery Time: ${provider.maxDeliveryTime} min',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Slider(
          value: provider.maxDeliveryTime.toDouble(),
          min: 15.0,
          max: 120.0,
          divisions: 21,
          onChanged: (value) {
            provider.setMaxDeliveryTime(value.round());
          },
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const ShimmerRestaurantList();
        }

        if (provider.restaurants.isEmpty && provider.searchQuery.isNotEmpty) {
          return _buildEmptyState();
        }

        if (provider.restaurants.isEmpty) {
          return _buildInitialState();
        }

        return Column(
          children: [
            _buildResultsHeader(provider),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: provider.restaurants.length,
                itemBuilder: (context, index) {
                  final restaurant = provider.restaurants[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: _RestaurantSearchTile(
                      restaurant: restaurant,
                      onTap: () => _navigateToRestaurant(context, restaurant),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResultsHeader(RestaurantProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${provider.restaurants.length} restaurants found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          PopupMenuButton<String>(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sort',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: AppColors.primary),
              ],
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'rating',
                child: Text('Highest Rated'),
              ),
              const PopupMenuItem(
                value: 'delivery_time',
                child: Text('Fastest Delivery'),
              ),
              const PopupMenuItem(
                value: 'delivery_fee',
                child: Text('Lowest Delivery Fee'),
              ),
              const PopupMenuItem(
                value: 'distance',
                child: Text('Distance'),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'rating':
                  provider.sortByRating();
                  break;
                case 'delivery_time':
                  provider.sortByDeliveryTime();
                  break;
                case 'delivery_fee':
                  provider.sortByDeliveryFee();
                  break;
                case 'distance':
                  provider.sortByDistance();
                  break;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    final popularSearches = MockDataService.getPopularSearches();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Searches',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popularSearches.map((search) {
              return GestureDetector(
                onTap: () {
                  _searchController.text = search;
                  context.read<RestaurantProvider>().setSearchQuery(search);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGrey,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    search,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Text(
            'Browse by Cuisine',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: MockDataService.getCuisineTypes().length,
            itemBuilder: (context, index) {
              final cuisine = MockDataService.getCuisineTypes()[index];
              return GestureDetector(
                onTap: () {
                  context.read<RestaurantProvider>().toggleCuisine(cuisine);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Center(
                    child: Text(
                      cuisine,
                      style: Theme.of(context).textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No restaurants found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<RestaurantProvider>().clearFilters();
              _searchController.clear();
            },
            child: const Text('Clear Search'),
          ),
        ],
      ),
    );
  }

  void _navigateToRestaurant(BuildContext context, Restaurant restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantDetailScreen(restaurant: restaurant),
      ),
    );
  }
}

class _RestaurantSearchTile extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const _RestaurantSearchTile({
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: restaurant.imageUrl,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const ShimmerLoading(),
                    errorWidget: (context, url, error) => Container(
                      width: 90,
                      height: 90,
                      color: AppColors.surfaceGrey,
                      child: const Icon(Icons.restaurant),
                    ),
                  ),
                  if (restaurant.hasPromo)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'PROMO',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textWhite,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!restaurant.isOpen)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'CLOSED',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textWhite,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.categoriesText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: AppColors.rating,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.rating.toString(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '(${restaurant.reviewCount})',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time,
                        color: AppColors.textSecondary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.deliveryTimeText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.deliveryFeeText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: restaurant.deliveryFee == 0.0 ? AppColors.success : AppColors.textSecondary,
                      fontWeight: restaurant.deliveryFee == 0.0 ? FontWeight.w600 : FontWeight.normal,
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
