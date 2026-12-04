part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 116 — PHONE VERIFICATION (OTP)
// ═══════════════════════════════════════════════════════════════════════════════

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  State<PhoneVerificationScreen> createState() => _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  int _countdown = 60;
  Timer? _timer;
  bool _loading = false;
  bool _success = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown == 0) {
        t.cancel();
      } else {
        if (mounted) setState(() => _countdown--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  String get _enteredOtp => _controllers.map((c) => c.text).join();
  String get _correctOtp => ProfileService.instance.generatedOtp;

  Future<void> _verify() async {
    if (_enteredOtp.length < 4) {
      setState(() { _errorMsg = 'Enter all 4 digits'; });
      return;
    }
    setState(() { _loading = true; _errorMsg = null; });
    await Future.delayed(const Duration(seconds: 2));
    if (_enteredOtp == _correctOtp) {
      final pending = ProfileService.instance.pendingPhone;
      if (pending != null) {
        await ProfileService.instance.confirmPhoneChange(pending);
      }
      setState(() { _loading = false; _success = true; });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pop(context); // pop verification
        Navigator.pop(context); // pop change phone
      }
    } else {
      setState(() {
        _loading = false;
        _errorMsg = 'Incorrect code. Try again. (Hint: $_correctOtp)';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingPhone = ProfileService.instance.pendingPhone ?? '';
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.ember,
        foregroundColor: AppColors.pureWhite,
        title: const Text(
          'Phone Verification',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.ember.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.sms_rounded, size: 60, color: AppColors.ember),
            ),
            const SizedBox(height: 24),
            Text(
              'Verification Code Sent',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText),
            ),
            const SizedBox(height: 10),
            Text(
              'We sent a 4-digit code to\n$pendingPhone',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 32),
            if (_success)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Colors.green, size: 24),
                    const SizedBox(width: 10),
                    Text('Phone number updated!', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryText)),
                  ],
                ),
              ),
            if (_errorMsg != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 20),
            // OTP digits
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                return Container(
                  width: 60,
                  height: 65,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _controllers[i].text.isNotEmpty ? AppColors.ember : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                      ),
                      onChanged: (v) {
                        setState(() {});
                        if (v.isNotEmpty && i < 3) {
                          _focusNodes[i + 1].requestFocus();
                        } else if (v.isEmpty && i > 0) {
                          _focusNodes[i - 1].requestFocus();
                        }
                        if (_enteredOtp.length == 4) _verify();
                      },
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _verify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ember,
                  foregroundColor: AppColors.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.pureWhite, strokeWidth: 2.5))
                    : const Text('Verify Code', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _countdown == 0 ? _startTimer : null,
              child: Text(
                _countdown > 0
                    ? 'Resend code in ${_countdown}s'
                    : 'Resend Code',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _countdown == 0 ? AppColors.ember : AppColors.secondaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
