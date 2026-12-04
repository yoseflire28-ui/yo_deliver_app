part of '../../../app/app.dart';

class PromotionOffer {
  const PromotionOffer({
    required this.id,
    required this.title,
    required this.discount,
    required this.description,
    required this.image,
    required this.expires,
    required this.restaurantIndex,
    this.foodIndex,
    this.minimumOrder = 300,
    this.maximumDiscount = 100,
    this.isExpired = false,
  });

  final String id;
  final String title;
  final String discount;
  final String description;
  final String image;
  final String expires;
  final int restaurantIndex;
  final int? foodIndex;
  final int minimumOrder;
  final int maximumDiscount;
  final bool isExpired;

  PhaseRestaurant get restaurant => _restaurants[restaurantIndex];
  MenuFood? get food => foodIndex == null ? null : _menuFoods[foodIndex!];
}

const _promotionOffers = <PromotionOffer>[
  PromotionOffer(
    id: 'habesha-30',
    title: '30% OFF selected meals',
    discount: '30% OFF',
    description: 'Enjoy traditional favorites for less at Habesha Kitchen.',
    image:
        'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=600&fit=crop&auto=format',
    expires: 'Dec 15, 2026',
    restaurantIndex: 0,
    foodIndex: 0,
    minimumOrder: 300,
    maximumDiscount: 120,
  ),
  PromotionOffer(
    id: 'buna-bogo',
    title: 'Buy 1 Get 1 Free',
    discount: 'BUY 1 GET 1',
    description: 'Share a Buna Bet favorite with someone special.',
    image:
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&fit=crop&auto=format',
    expires: 'Dec 05, 2026',
    restaurantIndex: 1,
    foodIndex: 28,
    minimumOrder: 200,
  ),
  PromotionOffer(
    id: 'fresh-delivery',
    title: 'Free delivery this week',
    discount: 'FREE DELIVERY',
    description: 'Order from Fresh Grill with no delivery fee.',
    image:
        'https://images.unsplash.com/photo-1544025162-d76694265947?w=600&fit=crop&auto=format',
    expires: 'Dec 12, 2026',
    restaurantIndex: 2,
    minimumOrder: 250,
  ),
  PromotionOffer(
    id: 'abesha-100',
    title: 'Save 100 ETB',
    discount: 'SAVE 100 ETB',
    description: 'A special saving on Abesha Traditional favorites.',
    image:
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=600&fit=crop&auto=format',
    expires: 'Dec 20, 2026',
    restaurantIndex: 3,
    foodIndex: 2,
    minimumOrder: 500,
    maximumDiscount: 100,
  ),
  PromotionOffer(
    id: 'eden-weekend',
    title: 'Weekend Special',
    discount: '20% OFF',
    description: 'Make the weekend delicious with Eden Restaurant.',
    image:
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=600&fit=crop&auto=format',
    expires: 'Nov 01, 2026',
    restaurantIndex: 4,
    foodIndex: 5,
    isExpired: true,
  ),
];

enum CouponType { percentage, fixed, freeDelivery }

class PromotionCoupon {
  const PromotionCoupon({
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    required this.minimumOrder,
    required this.maximumDiscount,
    required this.expires,
    this.restaurantIndex,
    this.isExpired = false,
    this.isUsed = false,
  });

  final String code;
  final String title;
  final String description;
  final CouponType type;
  final int value;
  final int minimumOrder;
  final int maximumDiscount;
  final String expires;
  final int? restaurantIndex;
  final bool isExpired;
  final bool isUsed;

  String get discountLabel => switch (type) {
    CouponType.percentage => '$value% OFF',
    CouponType.fixed => 'SAVE $value ETB',
    CouponType.freeDelivery => 'FREE DELIVERY',
  };

  String get eligibility => restaurantIndex == null
      ? 'Valid at participating Hossana restaurants'
      : 'Valid at ${_restaurants[restaurantIndex!].name}';

  int discountFor(int subtotal) {
    if (type == CouponType.freeDelivery) return 0;
    if (type == CouponType.fixed) return value;
    return (subtotal * value ~/ 100).clamp(0, maximumDiscount).toInt();
  }
}

const _promotionCoupons = <PromotionCoupon>[
  PromotionCoupon(
    code: 'YO20',
    title: 'A little something for you',
    description: 'Save 20% on your next eligible order.',
    type: CouponType.percentage,
    value: 20,
    minimumOrder: 300,
    maximumDiscount: 100,
    expires: 'Dec 31, 2026',
  ),
  PromotionCoupon(
    code: 'FOOD50',
    title: 'Foodie savings',
    description: 'Take 50 ETB off an eligible order.',
    type: CouponType.fixed,
    value: 50,
    minimumOrder: 250,
    maximumDiscount: 50,
    expires: 'Dec 20, 2026',
  ),
  PromotionCoupon(
    code: 'FREEDEL',
    title: 'Delivery on us',
    description: 'Enjoy free delivery on your next order.',
    type: CouponType.freeDelivery,
    value: 0,
    minimumOrder: 200,
    maximumDiscount: 0,
    expires: 'Dec 15, 2026',
  ),
  PromotionCoupon(
    code: 'WELCOME15',
    title: 'Welcome to YO Deliver',
    description: 'Take 15% off your first order at Habesha Kitchen.',
    type: CouponType.percentage,
    value: 15,
    minimumOrder: 200,
    maximumDiscount: 80,
    expires: 'Dec 31, 2026',
    restaurantIndex: 0,
  ),
  PromotionCoupon(
    code: 'USED10',
    title: 'Thank you for ordering',
    description: 'This coupon has already been used.',
    type: CouponType.percentage,
    value: 10,
    minimumOrder: 100,
    maximumDiscount: 50,
    expires: 'Nov 30, 2026',
    isUsed: true,
  ),
  PromotionCoupon(
    code: 'OLDSAVE',
    title: 'Past savings',
    description: 'This coupon has expired.',
    type: CouponType.fixed,
    value: 40,
    minimumOrder: 150,
    maximumDiscount: 40,
    expires: 'Oct 31, 2026',
    isExpired: true,
  ),
];

class PromotionHistoryEntry {
  const PromotionHistoryEntry({
    required this.title,
    required this.code,
    required this.restaurant,
    required this.orderReference,
    required this.discount,
    required this.orderTotal,
    required this.date,
    required this.isCoupon,
  });

  final String title;
  final String code;
  final String restaurant;
  final String orderReference;
  final int discount;
  final int orderTotal;
  final String date;
  final bool isCoupon;
}

const _promotionHistory = <PromotionHistoryEntry>[
  PromotionHistoryEntry(
    title: '20% off your meal',
    code: 'YO20',
    restaurant: 'Habesha Kitchen',
    orderReference: 'YD-1048',
    discount: 80,
    orderTotal: 400,
    date: 'Nov 18, 2026',
    isCoupon: true,
  ),
  PromotionHistoryEntry(
    title: 'Free delivery',
    code: 'FRESHDEL',
    restaurant: 'Fresh Grill',
    orderReference: 'YD-0991',
    discount: 35,
    orderTotal: 520,
    date: 'Nov 10, 2026',
    isCoupon: false,
  ),
];

class DiscountedFood {
  const DiscountedFood({
    required this.foodIndex,
    required this.restaurantIndex,
    required this.originalPrice,
    required this.discountedPrice,
    required this.discountPercent,
  });

  final int foodIndex;
  final int restaurantIndex;
  final int originalPrice;
  final int discountedPrice;
  final int discountPercent;

  MenuFood get food => _menuFoods[foodIndex];
  PhaseRestaurant get restaurant => _restaurants[restaurantIndex];
}

const _discountedFoods = <DiscountedFood>[
  DiscountedFood(
    foodIndex: 2,
    restaurantIndex: 0,
    originalPrice: 420,
    discountedPrice: 336,
    discountPercent: 20,
  ),
  DiscountedFood(
    foodIndex: 0,
    restaurantIndex: 0,
    originalPrice: 285,
    discountedPrice: 228,
    discountPercent: 20,
  ),
  DiscountedFood(
    foodIndex: 6,
    restaurantIndex: 3,
    originalPrice: 520,
    discountedPrice: 416,
    discountPercent: 20,
  ),
  DiscountedFood(
    foodIndex: 7,
    restaurantIndex: 2,
    originalPrice: 170,
    discountedPrice: 145,
    discountPercent: 15,
  ),
  DiscountedFood(
    foodIndex: 15,
    restaurantIndex: 1,
    originalPrice: 340,
    discountedPrice: 289,
    discountPercent: 15,
  ),
  DiscountedFood(
    foodIndex: 18,
    restaurantIndex: 4,
    originalPrice: 380,
    discountedPrice: 323,
    discountPercent: 15,
  ),
  DiscountedFood(
    foodIndex: 20,
    restaurantIndex: 2,
    originalPrice: 390,
    discountedPrice: 332,
    discountPercent: 15,
  ),
  DiscountedFood(
    foodIndex: 25,
    restaurantIndex: 1,
    originalPrice: 120,
    discountedPrice: 102,
    discountPercent: 15,
  ),
];
