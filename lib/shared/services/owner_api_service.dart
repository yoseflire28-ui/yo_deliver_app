import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'auth_api_service.dart';

class ApiRestaurant {
  const ApiRestaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.phone,
    required this.email,
    required this.address,
    required this.logoUrl,
    required this.coverImageUrl,
    required this.approvalStatus,
    required this.status,
  });

  final String id;
  final String name;
  final String? description;
  final String? phone;
  final String? email;
  final String? address;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? approvalStatus;
  final String? status;

  factory ApiRestaurant.fromJson(Map<dynamic, dynamic> json) {
    if (json['id'] == null || json['name'] is! String) {
      throw const FormatException('The restaurant response is invalid.');
    }
    return ApiRestaurant(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      logoUrl: json['logoUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      approvalStatus: json['approvalStatus'] as String?,
      status: json['status'] as String?,
    );
  }
}

class ApiOwnerDashboard {
  const ApiOwnerDashboard({
    required this.restaurant,
    required this.totalOrders,
    required this.pendingOrders,
    required this.activeOrders,
    required this.completedOrders,
    required this.foodItems,
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.popularFood,
    required this.salesTrend,
  });

  final ApiRestaurant? restaurant;
  final int totalOrders;
  final int pendingOrders;
  final int activeOrders;
  final int completedOrders;
  final int foodItems;
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;
  final List<ApiPopularFood> popularFood;
  final List<ApiSalesDay> salesTrend;

  factory ApiOwnerDashboard.fromJson(Map<dynamic, dynamic> json) {
    final stats = json['stats'];
    final restaurantValue = json['restaurant'];
    final popularValue = json['popularFood'];
    final trendValue = json['salesTrend'];
    if (stats is! Map ||
        (restaurantValue != null && restaurantValue is! Map) ||
        popularValue is! List ||
        trendValue is! List) {
      throw const FormatException('The owner dashboard response is invalid.');
    }

    return ApiOwnerDashboard(
      restaurant: restaurantValue == null
          ? null
          : ApiRestaurant.fromJson(restaurantValue as Map),
      totalOrders: _readInt(stats, 'totalOrders'),
      pendingOrders: _readInt(stats, 'pendingOrders'),
      activeOrders: _readInt(stats, 'activeOrders'),
      completedOrders: _readInt(stats, 'completedOrders'),
      foodItems: _readInt(stats, 'foodItems'),
      todayRevenue: _readDouble(stats, 'todayRevenue'),
      weekRevenue: _readDouble(stats, 'weekRevenue'),
      monthRevenue: _readDouble(stats, 'monthRevenue'),
      popularFood: List.unmodifiable(
        popularValue.map((item) {
          if (item is! Map) {
            throw const FormatException(
              'The owner dashboard response is invalid.',
            );
          }
          return ApiPopularFood.fromJson(item);
        }),
      ),
      salesTrend: List.unmodifiable(
        trendValue.map((item) {
          if (item is! Map) {
            throw const FormatException(
              'The owner dashboard response is invalid.',
            );
          }
          return ApiSalesDay.fromJson(item);
        }),
      ),
    );
  }
}

class ApiPopularFood {
  const ApiPopularFood({
    required this.food,
    required this.quantity,
    required this.revenue,
  });

  final String food;
  final int quantity;
  final double revenue;

  factory ApiPopularFood.fromJson(Map<dynamic, dynamic> json) {
    if (json['food'] is! String) {
      throw const FormatException('The popular food response is invalid.');
    }
    return ApiPopularFood(
      food: json['food'] as String,
      quantity: _readInt(json, 'quantity'),
      revenue: _readDouble(json, 'revenue'),
    );
  }
}

class ApiSalesDay {
  const ApiSalesDay({required this.date, required this.revenue});

  final DateTime date;
  final double revenue;

  factory ApiSalesDay.fromJson(Map<dynamic, dynamic> json) {
    final value = json['date'];
    if (value is! String) {
      throw const FormatException('The sales trend response is invalid.');
    }
    return ApiSalesDay(
      date: DateTime.parse(value),
      revenue: _readDouble(json, 'revenue'),
    );
  }
}

class ApiOwnerOrderLine {
  const ApiOwnerOrderLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.specialInstructions,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final double total;
  final String? specialInstructions;

  factory ApiOwnerOrderLine.fromJson(Map<dynamic, dynamic> json) {
    if (json['name'] is! String) {
      throw const FormatException('The order item response is invalid.');
    }
    return ApiOwnerOrderLine(
      name: json['name'] as String,
      quantity: _readInt(json, 'quantity'),
      unitPrice: _readDouble(json, 'unitPrice'),
      total: _readDouble(json, 'total'),
      specialInstructions: json['specialInstructions'] as String?,
    );
  }
}

class ApiOwnerOrder {
  const ApiOwnerOrder({
    required this.id,
    required this.orderCode,
    required this.customerName,
    required this.phone,
    required this.amount,
    required this.createdAt,
    required this.status,
    required this.type,
    required this.items,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.customerNote,
  });

  final String id;
  final String orderCode;
  final String customerName;
  final String phone;
  final double amount;
  final DateTime createdAt;
  final String status;
  final String type;
  final List<ApiOwnerOrderLine> items;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? customerNote;

  factory ApiOwnerOrder.fromJson(Map<dynamic, dynamic> json) {
    final itemsValue = json['items'];
    if (json['id'] == null ||
        json['orderCode'] is! String ||
        json['customerName'] is! String ||
        json['phone'] is! String ||
        json['createdAt'] is! String ||
        json['status'] is! String ||
        json['type'] is! String ||
        itemsValue is! List) {
      throw const FormatException('The owner order response is invalid.');
    }
    return ApiOwnerOrder(
      id: json['id'].toString(),
      orderCode: json['orderCode'] as String,
      customerName: json['customerName'] as String,
      phone: json['phone'] as String,
      amount: _readDouble(json, 'amount'),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: json['status'] as String,
      type: json['type'] as String,
      items: List.unmodifiable(
        itemsValue.map((item) {
          if (item is! Map) {
            throw const FormatException('The order item response is invalid.');
          }
          return ApiOwnerOrderLine.fromJson(item);
        }),
      ),
      paymentMethod: json['paymentMethod'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      customerNote: json['customerNote'] as String?,
    );
  }
}

int _readInt(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toInt();
  if (value is String) return int.parse(value);
  throw FormatException('The owner response field "$key" is invalid.');
}

double _readDouble(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.parse(value);
  throw FormatException('The owner response field "$key" is invalid.');
}

class OwnerApiService extends ChangeNotifier {
  OwnerApiService._();

  static final instance = OwnerApiService._();

  final ApiClient _api = ApiClient.instance;
  ApiUser? _profile;
  List<ApiRestaurant> _restaurants = const [];

  ApiUser? get profile => _profile;
  List<ApiRestaurant> get restaurants => List.unmodifiable(_restaurants);
  ApiRestaurant? get restaurant =>
      _restaurants.isEmpty ? null : _restaurants.first;

  Future<void> loadProfileAndRestaurants() async {
    try {
      final responses = await Future.wait([
        _api.dio.get<dynamic>('owner/profile'),
        _api.dio.get<dynamic>('owner/restaurant'),
      ]);
      final profileResponse = responses[0].data;
      final restaurantResponse = responses[1].data;
      if (profileResponse is! Map ||
          profileResponse['user'] is! Map ||
          restaurantResponse is! Map ||
          restaurantResponse['restaurants'] is! List) {
        throw const FormatException('The owner response is invalid.');
      }

      final profile = ApiUser.fromJson(profileResponse['user'] as Map);
      final restaurants = (restaurantResponse['restaurants'] as List)
          .map((item) {
            if (item is! Map) {
              throw const FormatException(
                'The restaurant response is invalid.',
              );
            }
            return ApiRestaurant.fromJson(item);
          })
          .toList(growable: false);
      _profile = profile;
      _restaurants = List.unmodifiable(restaurants);
      notifyListeners();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<ApiOwnerDashboard> loadDashboard() async {
    try {
      final response = await _api.dio.get<dynamic>('owner/dashboard');
      if (response.data is! Map) {
        throw const FormatException('The owner dashboard response is invalid.');
      }
      return ApiOwnerDashboard.fromJson(response.data as Map);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<ApiOwnerOrder>> loadOrders({
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final response = await _api.dio.get<dynamic>(
        'owner/orders',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      final data = response.data;
      if (data is! Map || data['orders'] is! List) {
        throw const FormatException('The owner orders response is invalid.');
      }
      return List.unmodifiable(
        (data['orders'] as List).map((item) {
          if (item is! Map) {
            throw const FormatException(
              'The owner orders response is invalid.',
            );
          }
          return ApiOwnerOrder.fromJson(item);
        }),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      await _api.dio.patch<dynamic>(
        'owner/orders/$orderId/status',
        data: {'status': status},
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  void clear() {
    _profile = null;
    _restaurants = const [];
    notifyListeners();
  }
}
