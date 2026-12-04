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
  String? _error;

  @override
  void dispose() {
    for (final c in _digits) {
      c.dispose();
    }
    super.dispose();
  }

  void _verify() {
    setState(
      () => _error =
          'Phone verification is unavailable until an SMS provider is configured.',
    );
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
                subtitle:
                    'Phone verification is unavailable until an SMS provider is configured.',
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
                child: Text(
                  'No verification code was sent.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Verify', onPressed: _verify),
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
