part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 122 — DELETE ACCOUNT CONFIRMATION
// ═══════════════════════════════════════════════════════════════════════════════

class DeleteAccountConfirmationScreen extends StatefulWidget {
  const DeleteAccountConfirmationScreen({super.key});

  @override
  State<DeleteAccountConfirmationScreen> createState() => _DeleteAccountConfirmationScreenState();
}

class _DeleteAccountConfirmationScreenState extends State<DeleteAccountConfirmationScreen> {
  bool _confirmed = false;
  bool _loading = false;
  bool _deleted = false;

  Future<void> _deleteAccount() async {
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please check the confirmation box to proceed.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() { _loading = true; });
    await Future.delayed(const Duration(seconds: 2));
    setState(() { _loading = false; _deleted = true; });
  }

  @override
  Widget build(BuildContext context) {
    if (_deleted) return _DeletedSuccessScreen();
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: AppColors.pureWhite,
        title: const Text(
          'Confirm Deletion',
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
            const SizedBox(height: 24),
            Center(
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.delete_forever_rounded, size: 72, color: Colors.red),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Final Confirmation',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryText),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'You are about to permanently delete your YO Deliver account. This cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.secondaryText, height: 1.5),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: const Text(
                '⚠️  All data, orders, addresses, payment methods, and preferences will be permanently erased. YO Deliver will not be able to recover this information.',
                style: TextStyle(fontSize: 13, color: Colors.red, height: 1.6),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => setState(() => _confirmed = !_confirmed),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _confirmed ? Colors.red : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _confirmed ? Colors.red : AppColors.border, width: 2),
                    ),
                    child: _confirmed
                        ? const Icon(Icons.check_rounded, color: AppColors.pureWhite, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'I understand that this action is irreversible and all my data will be permanently deleted.',
                      style: TextStyle(fontSize: 14, color: AppColors.primaryText, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_loading || !_confirmed) ? null : _deleteAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: AppColors.pureWhite,
                  disabledBackgroundColor: Colors.red.withValues(alpha: 0.4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.pureWhite, strokeWidth: 2.5))
                    : const Text('Delete My Account Forever', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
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
                child: Text('Cancel — Keep My Account', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryText)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _DeletedSuccessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, size: 72, color: AppColors.ember),
              ),
              const SizedBox(height: 28),
              Text(
                'Account Deleted',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primaryText),
              ),
              const SizedBox(height: 14),
              Text(
                'Your YO Deliver account has been permanently deleted.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.secondaryText, height: 1.5),
              ),
              const SizedBox(height: 36),
              ElevatedButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ember,
                  foregroundColor: AppColors.pureWhite,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Return to App', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
