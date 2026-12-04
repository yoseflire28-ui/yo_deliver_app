part of '../../../app/app.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});
  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _terms = false;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_name.text.isEmpty ||
        _phone.text.isEmpty ||
        _password.text.isEmpty ||
        _confirm.text.isEmpty) {
      setState(() => _error = 'Please complete all required fields.');
    } else if (!isValidEthiopianPhone(_phone.text)) {
      setState(() => _error = 'Enter a valid Ethiopian phone number.');
    } else if (_password.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
    } else if (_password.text != _confirm.text) {
      setState(() => _error = 'Passwords do not match.');
    } else if (!_terms) {
      setState(
        () => _error = 'Accept the Terms and Privacy Policy to continue.',
      );
    } else {
      setState(() => _loading = true);
      try {
        final user = await AuthApiService.instance.registerCustomer(
          fullName: _name.text.trim(),
          phone: _phone.text,
          password: _password.text,
        );
        await ProfileService.instance.updateProfile(
          name: user.fullName,
          phone: user.phone,
        );
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          AppRoutes.onboarding(
            OtpScreen(phone: user.phone, purpose: OtpPurpose.registration),
          ),
        );
      } on ApiException catch (error) {
        if (!mounted) return;
        setState(() => _error = error.message);
      } on FormatException {
        if (!mounted) return;
        setState(
          () => _error = 'Account creation returned an invalid response.',
        );
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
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
                title: 'Create account',
                subtitle: 'Join YO Deliver in a few quick steps',
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: yoInput('Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: yoInput(
                  'Phone number',
                  hint: '9XX XXX XXX',
                ).copyWith(prefixText: '+251 '),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: _obscure,
                decoration: yoInput(
                  'Password',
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
                decoration: yoInput('Confirm password'),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _terms,
                onChanged: (value) => setState(() => _terms = value ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.ember,
                title: const Text(
                  'I accept the Terms and Conditions',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.deepOrange,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              PrimaryButton(
                label: 'Create Account',
                onPressed: _submit,
                loading: _loading,
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    AppRoutes.onboarding(const SignInScreen()),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(color: AppColors.secondaryText),
                      children: [
                        TextSpan(
                          text: 'Sign In',
                          style: TextStyle(
                            color: AppColors.ember,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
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
