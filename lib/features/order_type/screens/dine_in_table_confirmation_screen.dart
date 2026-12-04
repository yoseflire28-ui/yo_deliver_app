part of '../../../app/app.dart';

class DineInTableConfirmationScreen extends StatefulWidget {
  const DineInTableConfirmationScreen({
    super.key,
    required this.restaurant,
    required this.scannedTableNumber,
    required this.qrPayload,
    this.initialData,
  });

  final PhaseRestaurant restaurant;
  final String scannedTableNumber;
  final String qrPayload;
  final DineInDetailsData? initialData;

  @override
  State<DineInTableConfirmationScreen> createState() =>
      _DineInTableConfirmationScreenState();
}

class _DineInTableConfirmationScreenState
    extends State<DineInTableConfirmationScreen> {
  int _guestCount = 2;
  String _diningZone = 'Main Dining Hall (Indoor)';
  late bool _isVerified;

  @override
  void initState() {
    super.initState();
    _guestCount = widget.initialData?.guestCount ?? 2;
    _diningZone = widget.initialData?.zone ?? 'Main Dining Hall (Indoor)';
    final qrResult = parseDineInQrPayload(widget.qrPayload, widget.restaurant);
    _isVerified =
        (widget.initialData?.isVerified ?? true) &&
        qrResult.status == DineInQrStatus.valid &&
        qrResult.tableNumber == widget.scannedTableNumber;
  }

  void _onConfirmDineIn() {
    if (!_isVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid table verification. Please scan your table QR again.',
          ),
          backgroundColor: AppColors.cardSurface,
        ),
      );
      return;
    }

    final dineInData = DineInDetailsData(
      restaurantName: widget.restaurant.name,
      tableNumber: widget.scannedTableNumber,
      location: 'Hossana, Main Avenue',
      qrPayload: widget.qrPayload,
      zone: _diningZone,
      guestCount: _guestCount,
      isVerified: _isVerified,
    );

    Navigator.push(
      context,
      AppRoutes.feature(
        OrderTypeConfirmationScreen(
          selectionState: OrderTypeSelectionState(
            type: OrderTypeOption.dineIn,
            restaurant: widget.restaurant,
            dineInDetails: dineInData,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const YoLogo(size: 34),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'Confirm Your Table',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "You're ordering for this table.",
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Main Table Confirmation Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.ember, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ember.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Verification Status Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDEF7EC),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: Color(0xFF0E9F6E),
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'QR Successfully Scanned',
                                    style: TextStyle(
                                      color: Color(0xFF03543F),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Dine-in Only',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Table Number Highlight Banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'ASSIGNED TABLE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.scannedTableNumber,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.deepOrange,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _diningZone,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Restaurant Information row
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                widget.restaurant.image,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 50,
                                  height: 50,
                                  color: AppColors.lightOrange,
                                  child: Icon(
                                    Icons.restaurant_rounded,
                                    color: AppColors.pureWhite,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.restaurant.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Hossana, Ethiopia • Table Service',
                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Guest Count Selector
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.people_alt_outlined,
                              size: 20,
                              color: AppColors.ember,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Number of Guests at Table',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [1, 2, 3, 4, 6].map((count) {
                            final isSelected = _guestCount == count;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _guestCount = count),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.ember
                                          : AppColors.background,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.ember
                                            : AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.primaryTextColor
                                            : AppColors.primaryText,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Important Dine-in Notes
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.lightOrange,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Table Ordering Protocol',
                                style: TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Once confirmed, your selected dishes will be cooked and served directly to this table. Please remain seated.',
                                style: TextStyle(
                                  color: AppColors.lightText,
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Sticky Bottom Actions (Primary & Secondary)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryButton(
                    key: const Key('confirm-dine-in-button'),
                    label: 'Confirm Dine-in',
                    onPressed: _onConfirmDineIn,
                  ),
                  const SizedBox(height: 8),
                  SecondaryButton(
                    label: 'Scan Again',
                    onPressed: () => Navigator.pop(context),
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
