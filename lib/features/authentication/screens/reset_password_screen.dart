part of '../../../app/app.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  bool get _longEnough => _password.text.length >= 8;
  bool get _hasNumber => _password.text.contains(RegExp(r'[0-9]'));
  bool get _hasUpper => _password.text.contains(RegExp(r'[A-Z]'));

  Future<void> _submit() async {
    if (!_longEnough || !_hasNumber || !_hasUpper) {
      setState(() => _error = 'Your password does not meet all requirements.');
    } else if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          AppRoutes.onboarding(const PasswordResetSuccessScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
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
                title: 'Create new password',
                subtitle: 'Choose a strong password you have not used before',
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _password,
                obscureText: _obscure,
                onChanged: (_) => setState(() {}),
                decoration: yoInput(
                  'New password',
                  suffix: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirm,
                obscureText: _obscure,
                decoration: yoInput('Confirm new password'),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value:
                      (_longEnough ? 1 : 0).toDouble() * 0.34 +
                      (_hasNumber ? 0.33 : 0) +
                      (_hasUpper ? 0.33 : 0),
                  minHeight: 6,
                  backgroundColor: AppColors.border,
                  color: AppColors.ember,
                ),
              ),
              const SizedBox(height: 12),
              _Requirement(label: 'At least 8 characters', met: _longEnough),
              _Requirement(label: 'Contains a number', met: _hasNumber),
              _Requirement(
                label: 'Contains an uppercase letter',
                met: _hasUpper,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.deepOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Reset Password',
                onPressed: _submit,
                loading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.label, required this.met});
  final String label;
  final bool met;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 18,
            color: met ? AppColors.ember : AppColors.secondaryText,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: met ? AppColors.primaryText : AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
