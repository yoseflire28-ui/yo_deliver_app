part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 120 — LOGOUT CONFIRMATION
// ═══════════════════════════════════════════════════════════════════════════════

class LogoutConfirmationScreen extends StatefulWidget {
  const LogoutConfirmationScreen({super.key});

  @override
  State<LogoutConfirmationScreen> createState() => _LogoutConfirmationScreenState();
}

class _LogoutConfirmationScreenState extends State<LogoutConfirmationScreen> {
  bool _loading = false;

  Future<void> _logout() async {
    setState(() { _loading = true; });
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      // Pop back to the root (profile tab)
      Navigator.of(context).popUntil((r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You have been logged out.'),
          backgroundColor: AppColors.ember,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.ember,
        foregroundColor: AppColors.pureWhite,
        title: const Text(
          'Log Out',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.deepOrange.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.logout_rounded, size: 72, color: AppColors.deepOrange),
            ),
            const SizedBox(height: 28),
            Text(
              'Log Out of YO Deliver?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Text(
              'You\'ll need to sign in again to access your orders, favorites, and account preferences.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.secondaryText, height: 1.5),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepOrange,
                  foregroundColor: AppColors.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.pureWhite, strokeWidth: 2.5))
                    : const Text('Yes, Log Out', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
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
                child: Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primaryText),
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
