part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 115 — CHANGE PHONE NUMBER
// ═══════════════════════════════════════════════════════════════════════════════

class ChangePhoneScreen extends StatefulWidget {
  const ChangePhoneScreen({super.key});

  @override
  State<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends State<ChangePhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; });
    ProfileService.instance.setPendingPhone(_phoneCtrl.text.trim());
    await Future.delayed(const Duration(seconds: 1));
    setState(() { _loading = false; });
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PhoneVerificationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPhone = ProfileService.instance.profile.phone;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.ember,
        foregroundColor: AppColors.pureWhite,
        title: const Text(
          'Change Phone Number',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ember.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone_android_rounded, color: AppColors.ember, size: 24),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Number',
                          style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                        Text(
                          currentPhone,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primaryText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'New Phone Number',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryText),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(color: AppColors.primaryText),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    hintText: '+251 9XX XXX XXX',
                    hintStyle: TextStyle(color: AppColors.secondaryText),
                    prefixIcon: Icon(Icons.phone_rounded, color: AppColors.ember),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Phone number is required';
                    if (v.trim().length < 9) return 'Enter a valid phone number';
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'A verification code will be sent to this number.',
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _sendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ember,
                    foregroundColor: AppColors.pureWhite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(color: AppColors.pureWhite, strokeWidth: 2.5),
                        )
                      : const Text('Send Verification Code', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
