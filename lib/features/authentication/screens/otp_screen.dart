part of '../../../app/app.dart';

enum OtpPurpose { registration, recovery }

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone, required this.purpose});
  final String phone;
  final OtpPurpose purpose;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _digits = List.generate(
    6,
    (_) => TextEditingController(),
  );
  int _seconds = 30;
  Timer? _timer;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds == 0) return;
      setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _digits) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _digits.map((c) => c.text).join();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-digit verification code.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    if (widget.purpose == OtpPurpose.registration) {
      Navigator.pushReplacement(
        context,
        AppRoutes.onboarding(const AccountSetupScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        AppRoutes.onboarding(const ResetPasswordScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthHeader(
                title: 'Verify your phone number',
                subtitle: 'Enter the 6-digit code sent to',
              ),
              const SizedBox(height: 8),
              Text(
                widget.phone,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.ember,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: List.generate(
                  6,
                  (i) => Expanded(
                    child: Container(
                      height: 58,
                      margin: EdgeInsets.only(right: i == 5 ? 0 : 8),
                      child: TextField(
                        controller: _digits[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: yoInput('').copyWith(counterText: ''),
                        onChanged: (value) {
                          if (value.isNotEmpty && i < 5) {
                            FocusScope.of(context).nextFocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.deepOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Center(
                child: _seconds > 0
                    ? Text(
                        'Resend code in 0:${_seconds.toString().padLeft(2, '0')}',
                        style: TextStyle(color: AppColors.secondaryText),
                      )
                    : TextButton(
                        onPressed: () => setState(() => _seconds = 30),
                        child: const Text(
                          'Resend code',
                          style: TextStyle(
                            color: AppColors.ember,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Verify',
                onPressed: _verify,
                loading: _loading,
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Change phone number',
                    style: TextStyle(
                      color: AppColors.ember,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
