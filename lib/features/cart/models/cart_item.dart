part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// CART MODELS — Phase 6
// ═══════════════════════════════════════════════════════════════════════════════

/// A single item entry in the cart with full customization state.
class CartItem {
  CartItem({
    String? id,
    required this.food,
    required this.restaurant,
    this.quantity = 1,
    this.size = 'Regular',
    this.spiceLevel = 'Medium',
    this.extraInjera = false,
    this.extraSauce = false,
    this.extraCheese = false,
    this.noOnion = false,
    this.noTomato = false,
    this.specialInstructions = '',
  }) : id = id ?? UniqueKey().toString();

  final String id;
  final MenuFood food;
  final PhaseRestaurant restaurant;
  int quantity;
  String size;
  String spiceLevel;
  bool extraInjera;
  bool extraSauce;
  bool extraCheese;
  bool noOnion;
  bool noTomato;
  String specialInstructions;

  int get addonCost {
    var cost = 0;
    if (size == 'Large') cost += 50;
    if (size == 'Small') cost -= 30;
    if (extraInjera) cost += 30;
    if (extraSauce) cost += 20;
    if (extraCheese) cost += 25;
    return cost;
  }

  int get unitPrice => (food.price + addonCost).clamp(10, 99999);
  int get lineTotal => unitPrice * quantity;

  List<String> get selectedOptions {
    final opts = <String>[];
    if (size != 'Regular') {
      opts.add('Size: $size');
    }
    opts.add('$spiceLevel spice');
    if (extraInjera) opts.add('+Extra injera');
    if (extraSauce) opts.add('+Extra sauce');
    if (extraCheese) opts.add('+Extra cheese');
    if (noOnion) opts.add('No onions');
    if (noTomato) opts.add('No tomato');
    if (specialInstructions.isNotEmpty) {
      opts.add('Note: "$specialInstructions"');
    }
    return opts;
  }

  CartItem copyWith({
    String? id,
    MenuFood? food,
    PhaseRestaurant? restaurant,
    int? quantity,
    String? size,
    String? spiceLevel,
    bool? extraInjera,
    bool? extraSauce,
    bool? extraCheese,
    bool? noOnion,
    bool? noTomato,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id ?? this.id,
      food: food ?? this.food,
      restaurant: restaurant ?? this.restaurant,
      quantity: quantity ?? this.quantity,
      size: size ?? this.size,
      spiceLevel: spiceLevel ?? this.spiceLevel,
      extraInjera: extraInjera ?? this.extraInjera,
      extraSauce: extraSauce ?? this.extraSauce,
      extraCheese: extraCheese ?? this.extraCheese,
      noOnion: noOnion ?? this.noOnion,
      noTomato: noTomato ?? this.noTomato,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}
