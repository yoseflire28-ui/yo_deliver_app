part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 121 — DELETE ACCOUNT
// ═══════════════════════════════════════════════════════════════════════════════

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  String _selectedReason = '';

  static const List<String> _reasons = [
    'I found a better alternative',
    'Too many technical issues',
    'Privacy concerns',
    'Service not available in my area',
    'I created a duplicate account',
    'Other reason',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.ember,
        foregroundColor: AppColors.pureWhite,
        title: const Text(
          'Delete Account',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Warning banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_rounded, color: Colors.red, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'This Action is Permanent',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.red),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Deleting your account cannot be undone. All your data, orders, addresses, and preferences will be permanently removed.',
                          style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'What will be deleted:',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primaryText),
            ),
            const SizedBox(height: 10),
            ...[
              ('Your profile and personal data', Icons.person_off_rounded),
              ('All saved addresses', Icons.location_off_rounded),
              ('Order history and receipts', Icons.receipt_long_rounded),
              ('Favorites and preferences', Icons.favorite_border_rounded),
              ('Payment methods on file', Icons.credit_card_off_rounded),
            ].map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(item.$2, color: Colors.red, size: 18),
                  const SizedBox(width: 10),
                  Text(item.$1, style: TextStyle(fontSize: 14, color: AppColors.primaryText)),
                ],
              ),
            )),
            const SizedBox(height: 24),
            Text(
              'Reason for leaving (optional):',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryText),
            ),
            const SizedBox(height: 10),
            ..._reasons.map((reason) {
              final selected = _selectedReason == reason;
              return GestureDetector(
                onTap: () => setState(() => _selectedReason = selected ? '' : reason),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? Colors.red.withValues(alpha: 0.06) : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? Colors.red : AppColors.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                        color: selected ? Colors.red : AppColors.secondaryText,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(reason, style: TextStyle(color: AppColors.primaryText))),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DeleteAccountConfirmationScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: AppColors.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Continue to Deletion', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryText,
                  side: BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('Keep My Account', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryText)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
