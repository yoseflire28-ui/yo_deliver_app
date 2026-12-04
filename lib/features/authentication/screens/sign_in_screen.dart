part of '../../../app/app.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phone = TextEditingController(text: '+251 9');
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  bool get _validPhone => RegExp(
    r'^\+251\s?9\d{8}$',
  ).hasMatch(_phone.text.replaceAll(' ', '').replaceAll(RegExp(r'\(.*\)'), ''));

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_phone.text.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your phone number and password.');
      return;
    }
    if (!_validPhone) {
      setState(() => _error = 'Enter a valid Ethiopian phone number.');
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthApiService.instance.login(
        phone: _phone.text,
        password: _password.text,
        role: 'customer',
      );
      final user = await UserApiService.instance.fetchCurrentUser();
      await ProfileService.instance.updateProfile(
        name: user.fullName,
        phone: user.phone,
        email: user.email ?? '',
        photoUrl: user.profileImageUrl ?? '',
      );
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(AppRoutes.onboarding(const MainShell(isGuest: false)));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on FormatException {
      if (!mounted) return;
      setState(
        () => _error = 'Sign-in returned an invalid response. Please retry.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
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
                title: 'Welcome back',
                subtitle: 'Sign in to continue to YO Deliver',
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: yoInput('Phone number', hint: '+251 9XX XXX XXX'),
              ),
              const SizedBox(height: 16),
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
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.deepOrange,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    AppRoutes.onboarding(const ForgotPasswordScreen()),
                  ),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: AppColors.ember,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Sign In',
                onPressed: _submit,
                loading: _loading,
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    AppRoutes.onboarding(const CreateAccountScreen()),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: 'New to YO Deliver? ',
                      style: TextStyle(color: AppColors.secondaryText),
                      children: [
                        TextSpan(
                          text: 'Create Account',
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
