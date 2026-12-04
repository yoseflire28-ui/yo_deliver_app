part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 71 — ADDRESS MAP (MOCK MAP — No real map SDK)
// ═══════════════════════════════════════════════════════════════════════════════

class AddressMapScreen extends StatefulWidget {
  const AddressMapScreen({super.key});

  @override
  State<AddressMapScreen> createState() => _AddressMapScreenState();
}

class _AddressMapScreenState extends State<AddressMapScreen> with SingleTickerProviderStateMixin {
  double _pinX = 0.5; // relative 0..1
  double _pinY = 0.5;
  String _locationLabel = 'Hossana Town Center';
  bool _locating = false;

  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;

  final List<_MockMapPoi> _pois = const [
    _MockMapPoi('Medhanialem Church', 0.28, 0.35),
    _MockMapPoi('Hossana Stadium', 0.62, 0.42),
    _MockMapPoi('CBE Bank', 0.45, 0.60),
    _MockMapPoi('Hossana Market', 0.70, 0.28),
    _MockMapPoi('Bus Terminal', 0.20, 0.72),
    _MockMapPoi('University', 0.80, 0.70),
  ];

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    setState(() { _locating = true; });
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    setState(() {
      _locating = false;
      _pinX = 0.5;
      _pinY = 0.5;
      _locationLabel = 'Your Current Location, Hossana';
    });
  }

  void _confirmLocation() {
    Navigator.pop(context, {'lat': 7.5558 + (_pinX - 0.5) * 0.01, 'lng': 37.8486 + (_pinY - 0.5) * 0.01});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        backgroundColor: AppColors.dark,
        elevation: 0,
        leading: BackButton(color: AppColors.cardSurface, onPressed: () => Navigator.pop(context)),
        title: Text('Pin Your Location', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryTextColor)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Map area
          Expanded(
            child: GestureDetector(
              onTapDown: (d) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null) return;
                final localPos = d.localPosition;
                final size = box.size;
                setState(() {
                  _pinX = (localPos.dx / size.width).clamp(0.05, 0.95);
                  _pinY = (localPos.dy / size.height).clamp(0.05, 0.95);
                  _locationLabel = _nearestPoi(_pinX, _pinY)?.name ?? 'Hossana, Ethiopia';
                });
              },
              child: Stack(
                children: [
                  // Mock map grid
                  CustomPaint(
                    painter: _MockMapPainter(pois: _pois),
                    size: Size.infinite,
                  ),
                  // POI labels
                  ..._pois.map((p) => _PoiLabel(poi: p)),
                  // Animated pin
                  AnimatedBuilder(
                    animation: _bounceAnim,
                    builder: (_, child) => Positioned(
                      left: 0,
                      top: 0,
                      right: 0,
                      bottom: 0,
                      child: LayoutBuilder(
                        builder: (_, constraints) {
                          final x = _pinX * constraints.maxWidth;
                          final y = _pinY * constraints.maxHeight + _bounceAnim.value;
                          return Stack(
                            children: [
                              Positioned(
                                left: x - 20,
                                top: y - 44,
                                child: child!,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.ember,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: AppColors.ember.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)],
                          ),
                          child: Icon(Icons.location_on_rounded, color: AppColors.primaryTextColor, size: 22),
                        ),
                        Container(
                          width: 4,
                          height: 10,
                          color: AppColors.ember,
                        ),
                      ],
                    ),
                  ),
                  // "Tap to pin" instruction
                  Positioned(
                    top: 16,
                    left: 0, right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.dark.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Tap the map to pin your location', style: TextStyle(color: AppColors.primaryTextColor, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom panel
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            color: AppColors.cardSurface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.ember, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _locationLabel,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${(7.5558 + (_pinX - 0.5) * 0.01).toStringAsFixed(4)}°N, ${(37.8486 + (_pinY - 0.5) * 0.01).toStringAsFixed(4)}°E',
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _locating ? null : _locateMe,
                        icon: _locating
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ember))
                            : const Icon(Icons.my_location_rounded, color: AppColors.ember, size: 18),
                        label: Text(_locating ? 'Locating...' : 'Use My Location',
                            style: const TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.ember, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(label: 'Confirm Location', onPressed: _confirmLocation),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _MockMapPoi? _nearestPoi(double x, double y) {
    _MockMapPoi? nearest;
    double minDist = double.infinity;
    for (final p in _pois) {
      final d = (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y);
      if (d < minDist && d < 0.03) {
        minDist = d;
        nearest = p;
      }
    }
    return nearest;
  }
}

class _MockMapPoi {
  const _MockMapPoi(this.name, this.x, this.y);
  final String name;
  final double x;
  final double y;
}

class _PoiLabel extends StatelessWidget {
  const _PoiLabel({required this.poi});
  final _MockMapPoi poi;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) => Positioned(
        left: poi.x * constraints.maxWidth - 40,
        top: poi.y * constraints.maxHeight - 10,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.cardSurface.withOpacity(0.7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(poi.name, style: const TextStyle(fontSize: 8, color: AppColors.lightText, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _MockMapPainter extends CustomPainter {
  const _MockMapPainter({required this.pois});
  final List<_MockMapPoi> pois;

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1A2820));

    // Grid — horizontal roads
    final roadPaint = Paint()..color = const Color(0xFF2A3D30)..strokeWidth = 2;
    final majorRoadPaint = Paint()..color = const Color(0xFF3A5040)..strokeWidth = 4;

    for (int i = 1; i < 10; i++) {
      final y = size.height * i / 10;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), i % 3 == 0 ? majorRoadPaint : roadPaint);
    }
    for (int i = 1; i < 10; i++) {
      final x = size.width * i / 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), i % 3 == 0 ? majorRoadPaint : roadPaint);
    }

    // Blocks
    final blockPaint = Paint()..color = const Color(0xFF243025);
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * (col * 3 + 1) / 10 + 4,
              size.height * (row * 3 + 1) / 10 + 4,
              size.width * 2 / 10 - 8,
              size.height * 2 / 10 - 8,
            ),
            const Radius.circular(6),
          ),
          blockPaint,
        );
      }
    }

    // POI dots
    final poiPaint = Paint()..color = AppColors.primary;
    for (final p in pois) {
      canvas.drawCircle(Offset(p.x * size.width, p.y * size.height), 5, poiPaint);
    }
  }

  @override
  bool shouldRepaint(_MockMapPainter old) => false;
}
