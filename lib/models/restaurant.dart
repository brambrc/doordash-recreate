import 'food_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String coverImageUrl;
  final double rating;
  final int reviewCount;
  final List<String> categories;
  final String address;
  final double latitude;
  final double longitude;
  final double deliveryFee;
  final double minimumOrder;
  final int deliveryTime; // in minutes
  final bool isOpen;
  final bool isFeatured;
  final bool hasPromo;
  final String? promoText;
  final double? discountPercentage;
  final List<FoodItem> menu;
  final List<String> popularItems;
  final RestaurantHours hours;

  const Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.coverImageUrl,
    required this.rating,
    required this.reviewCount,
    required this.categories,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.deliveryTime,
    required this.isOpen,
    required this.isFeatured,
    required this.hasPromo,
    this.promoText,
    this.discountPercentage,
    required this.menu,
    required this.popularItems,
    required this.hours,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      coverImageUrl: json['coverImageUrl'],
      rating: json['rating'].toDouble(),
      reviewCount: json['reviewCount'],
      categories: List<String>.from(json['categories']),
      address: json['address'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      minimumOrder: json['minimumOrder'].toDouble(),
      deliveryTime: json['deliveryTime'],
      isOpen: json['isOpen'],
      isFeatured: json['isFeatured'],
      hasPromo: json['hasPromo'],
      promoText: json['promoText'],
      discountPercentage: json['discountPercentage']?.toDouble(),
      menu: (json['menu'] as List)
          .map((item) => FoodItem.fromJson(item))
          .toList(),
      popularItems: List<String>.from(json['popularItems']),
      hours: RestaurantHours.fromJson(json['hours']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'coverImageUrl': coverImageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'categories': categories,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'deliveryFee': deliveryFee,
      'minimumOrder': minimumOrder,
      'deliveryTime': deliveryTime,
      'isOpen': isOpen,
      'isFeatured': isFeatured,
      'hasPromo': hasPromo,
      'promoText': promoText,
      'discountPercentage': discountPercentage,
      'menu': menu.map((item) => item.toJson()).toList(),
      'popularItems': popularItems,
      'hours': hours.toJson(),
    };
  }

  String get deliveryTimeText {
    return '$deliveryTime-${deliveryTime + 10} min';
  }

  String get deliveryFeeText {
    return deliveryFee == 0.0 ? 'Free delivery' : '\$${deliveryFee.toStringAsFixed(2)} delivery fee';
  }

  String get categoriesText {
    return categories.join(' • ');
  }
}

class RestaurantHours {
  final Map<String, TimeRange> schedule;

  const RestaurantHours({required this.schedule});

  factory RestaurantHours.fromJson(Map<String, dynamic> json) {
    final schedule = <String, TimeRange>{};
    json.forEach((day, timeRange) {
      schedule[day] = TimeRange.fromJson(timeRange);
    });
    return RestaurantHours(schedule: schedule);
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    schedule.forEach((day, timeRange) {
      json[day] = timeRange.toJson();
    });
    return json;
  }

  bool isOpenAt(DateTime dateTime) {
    final dayName = _getDayName(dateTime.weekday);
    final timeRange = schedule[dayName];
    if (timeRange == null) return false;
    
    final currentTime = TimeOfDay.fromDateTime(dateTime);
    return timeRange.isWithinRange(currentTime);
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'monday';
      case 2: return 'tuesday';
      case 3: return 'wednesday';
      case 4: return 'thursday';
      case 5: return 'friday';
      case 6: return 'saturday';
      case 7: return 'sunday';
      default: return 'monday';
    }
  }
}

class TimeRange {
  final TimeOfDay start;
  final TimeOfDay end;
  final bool isOpen;

  const TimeRange({
    required this.start,
    required this.end,
    this.isOpen = true,
  });

  factory TimeRange.fromJson(Map<String, dynamic> json) {
    return TimeRange(
      start: TimeOfDay(
        hour: json['start']['hour'],
        minute: json['start']['minute'],
      ),
      end: TimeOfDay(
        hour: json['end']['hour'],
        minute: json['end']['minute'],
      ),
      isOpen: json['isOpen'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': {
        'hour': start.hour,
        'minute': start.minute,
      },
      'end': {
        'hour': end.hour,
        'minute': end.minute,
      },
      'isOpen': isOpen,
    };
  }

  bool isWithinRange(TimeOfDay time) {
    if (!isOpen) return false;
    
    final timeInMinutes = time.hour * 60 + time.minute;
    final startInMinutes = start.hour * 60 + start.minute;
    final endInMinutes = end.hour * 60 + end.minute;
    
    if (startInMinutes <= endInMinutes) {
      return timeInMinutes >= startInMinutes && timeInMinutes <= endInMinutes;
    } else {
      // Crosses midnight
      return timeInMinutes >= startInMinutes || timeInMinutes <= endInMinutes;
    }
  }
}

class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  factory TimeOfDay.fromDateTime(DateTime dateTime) {
    return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
  }

  @override
  String toString() {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute $period';
  }
}
