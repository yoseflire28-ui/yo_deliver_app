part of '../../../app/app.dart';

class PhaseRestaurant {
  const PhaseRestaurant({
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.reviews,
    required this.time,
    required this.fee,
    required this.distance,
    required this.image,
    this.open = true,
    this.isAvailable = true,
    this.badge,
  });

  final String name;
  final String cuisine;
  final double rating;
  final int reviews;
  final String time;
  final String fee;
  final String distance;
  final String image;
  final bool open;
  final bool isAvailable;
  final String? badge;
}

const _restaurants = <PhaseRestaurant>[
  PhaseRestaurant(
    name: 'Habesha Kitchen',
    cuisine: 'Traditional Ethiopian',
    rating: 4.9,
    reviews: 482,
    time: '20–30 min',
    fee: 'Free delivery',
    distance: '1.2 km',
    image:
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600&fit=crop&auto=format',
    badge: 'Recommended',
  ),
  PhaseRestaurant(
    name: 'Buna Bet',
    cuisine: 'Coffee & Light Meals',
    rating: 4.8,
    reviews: 316,
    time: '15–25 min',
    fee: 'Free delivery',
    distance: '0.8 km',
    image:
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&fit=crop&auto=format',
    badge: 'Popular',
  ),
  PhaseRestaurant(
    name: 'Fresh Grill',
    cuisine: 'Grilled & Ethiopian',
    rating: 4.7,
    reviews: 254,
    time: '25–35 min',
    fee: '35 ETB',
    distance: '2.1 km',
    image:
        'https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=600&fit=crop&auto=format',
  ),
  PhaseRestaurant(
    name: 'Abesha Traditional',
    cuisine: 'Traditional Ethiopian',
    rating: 4.6,
    reviews: 198,
    time: '30–40 min',
    fee: '25 ETB',
    distance: '2.8 km',
    image:
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=600&fit=crop&auto=format',
  ),
  PhaseRestaurant(
    name: 'Eden Restaurant',
    cuisine: 'International & Local',
    rating: 4.5,
    reviews: 174,
    time: '20–30 min',
    fee: '20 ETB',
    distance: '1.7 km',
    image:
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=600&fit=crop&auto=format',
  ),
  PhaseRestaurant(
    name: 'Family Restaurant',
    cuisine: 'Family Meals',
    rating: 4.4,
    reviews: 143,
    time: '35–45 min',
    fee: '30 ETB',
    distance: '3.2 km',
    image:
        'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=600&fit=crop&auto=format',
  ),
  PhaseRestaurant(
    name: 'Sheger Restaurant',
    cuisine: 'Ethiopian & Fast Food',
    rating: 4.3,
    reviews: 121,
    time: '25–35 min',
    fee: '25 ETB',
    distance: '2.4 km',
    image:
        'https://images.unsplash.com/photo-1537047902294-62a40c20a6ae?w=600&fit=crop&auto=format',
  ),
  PhaseRestaurant(
    name: 'Hossana Burger House',
    cuisine: 'Burgers & Snacks',
    rating: 4.2,
    reviews: 96,
    time: '20–30 min',
    fee: '40 ETB',
    distance: '1.9 km',
    image:
        'https://images.unsplash.com/photo-1555992336-03a23c7b20ee?w=600&fit=crop&auto=format',
    open: false,
  ),
];
