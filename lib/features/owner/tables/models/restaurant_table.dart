part of '../../../../app/app.dart';

enum RestaurantTableStatus { available, occupied, reserved, unavailable }

extension RestaurantTableStatusLabel on RestaurantTableStatus {
  String get label => switch (this) {
    RestaurantTableStatus.available => 'Available',
    RestaurantTableStatus.occupied => 'Occupied',
    RestaurantTableStatus.reserved => 'Reserved',
    RestaurantTableStatus.unavailable => 'Unavailable',
  };
}

class RestaurantTable {
  const RestaurantTable({
    required this.id,
    required this.number,
    required this.capacity,
    required this.status,
    required this.qrToken,
    this.description = '',
    this.qrActive = true,
  });

  final String id;
  final String number;
  final int capacity;
  final String description;
  final RestaurantTableStatus status;
  final String qrToken;
  final bool qrActive;

  RestaurantTable copyWith({
    String? number,
    int? capacity,
    String? description,
    RestaurantTableStatus? status,
    String? qrToken,
    bool? qrActive,
  }) => RestaurantTable(
    id: id,
    number: number ?? this.number,
    capacity: capacity ?? this.capacity,
    description: description ?? this.description,
    status: status ?? this.status,
    qrToken: qrToken ?? this.qrToken,
    qrActive: qrActive ?? this.qrActive,
  );
}

class RestaurantTableService extends ChangeNotifier {
  RestaurantTableService._() {
    _tables.addAll([
      _seed('table-01', '1', 2, RestaurantTableStatus.available, 'Window seat'),
      _seed(
        'table-02',
        '2',
        4,
        RestaurantTableStatus.occupied,
        'Near the entrance',
      ),
      _seed(
        'table-03',
        '3',
        4,
        RestaurantTableStatus.available,
        'Family table',
      ),
      _seed(
        'table-04',
        '4',
        6,
        RestaurantTableStatus.reserved,
        'Large group table',
      ),
      _seed(
        'table-05',
        '5',
        2,
        RestaurantTableStatus.available,
        'Quiet corner',
      ),
      _seed(
        'table-06',
        '6',
        4,
        RestaurantTableStatus.unavailable,
        'By the counter',
      ),
    ]);
  }

  static final instance = RestaurantTableService._();

  final List<RestaurantTable> _tables = [];
  final Set<String> _usedQrTokens = {};
  int _nextId = 7;

  static const restaurantId = 'hossana-spice-house';
  static const restaurantName = 'Hossana Spice House';

  List<RestaurantTable> get tables => List.unmodifiable(_tables);
  int get availableCount => _tables
      .where((table) => table.status == RestaurantTableStatus.available)
      .length;
  int get occupiedCount => _tables
      .where((table) => table.status == RestaurantTableStatus.occupied)
      .length;

  RestaurantTable _seed(
    String id,
    String number,
    int capacity,
    RestaurantTableStatus status,
    String description,
  ) => RestaurantTable(
    id: id,
    number: number,
    capacity: capacity,
    status: status,
    description: description,
    qrToken: _newToken(),
  );

  String _newToken() {
    final random = math.Random.secure();
    late String token;
    do {
      token = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    } while (!_usedQrTokens.add(token));
    return token;
  }

  String qrPayload(RestaurantTable table) =>
      'yodeliver://restaurant/$restaurantId/table/${table.id}?token=${table.qrToken}';

  bool isNumberAvailable(String number, {String? excludingId}) => !_tables.any(
    (table) =>
        table.id != excludingId &&
        table.number.toLowerCase() == number.trim().toLowerCase(),
  );

  void add({
    required String number,
    required int capacity,
    required String description,
    required RestaurantTableStatus status,
  }) {
    final cleanNumber = number.trim();
    if (!isNumberAvailable(cleanNumber)) {
      throw ArgumentError('A table with that number already exists.');
    }
    _tables.add(
      RestaurantTable(
        id: 'table-${_nextId.toString().padLeft(2, '0')}',
        number: cleanNumber,
        capacity: capacity,
        description: description.trim(),
        status: status,
        qrToken: _newToken(),
      ),
    );
    _nextId++;
    notifyListeners();
  }

  void update(
    RestaurantTable table, {
    required String number,
    required int capacity,
    required String description,
    required RestaurantTableStatus status,
  }) {
    final index = _tables.indexWhere((item) => item.id == table.id);
    if (index < 0) throw StateError('This table is no longer available.');
    final cleanNumber = number.trim();
    if (!isNumberAvailable(cleanNumber, excludingId: table.id)) {
      throw ArgumentError('A table with that number already exists.');
    }
    _tables[index] = table.copyWith(
      number: cleanNumber,
      capacity: capacity,
      description: description.trim(),
      status: status,
    );
    notifyListeners();
  }

  void delete(String id) {
    _tables.removeWhere((table) => table.id == id);
    notifyListeners();
  }

  void setStatus(String id, RestaurantTableStatus status) {
    final index = _tables.indexWhere((table) => table.id == id);
    if (index < 0) throw StateError('This table is no longer available.');
    _tables[index] = _tables[index].copyWith(status: status);
    notifyListeners();
  }

  RestaurantTable regenerateQr(String id) {
    final index = _tables.indexWhere((table) => table.id == id);
    if (index < 0) throw StateError('This table is no longer available.');
    _tables[index] = _tables[index].copyWith(
      qrToken: _newToken(),
      qrActive: true,
    );
    notifyListeners();
    return _tables[index];
  }

  void setQrActive(String id, bool active) {
    final index = _tables.indexWhere((table) => table.id == id);
    if (index < 0) throw StateError('This table is no longer available.');
    _tables[index] = _tables[index].copyWith(qrActive: active);
    notifyListeners();
  }
}
