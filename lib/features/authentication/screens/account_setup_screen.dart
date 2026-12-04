part of '../../../app/app.dart';

class AccountSetupScreen extends StatefulWidget {
  const AccountSetupScreen({super.key});
  @override
  State<AccountSetupScreen> createState() => _AccountSetupScreenState();
}

class _AccountSetupScreenState extends State<AccountSetupScreen> {
  final _name = TextEditingController(text: 'Abel Tesfaye');
  final _phone = TextEditingController(text: '+251 9XX XXX XXX');
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              AppRoutes.onboarding(const MainShell(isGuest: false)),
            ),
            child: const Text(
              'Skip',
              style: TextStyle(
                color: AppColors.ember,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthHeader(
                title: 'Complete your profile',
                subtitle: 'Add a few details to personalize your experience',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: AppColors.lightOrange,
                        child: Icon(
                          Icons.person_rounded,
                          size: 52,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.ember,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: AppColors.primaryTextColor,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const LinearProgressIndicator(
                        value: 0.75,
                        minHeight: 8,
                        backgroundColor: AppColors.border,
                        color: AppColors.ember,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(controller: _name, decoration: yoInput('Full name')),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                enabled: false,
                decoration: yoInput('Phone number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: yoInput('Email (optional)'),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Continue',
                onPressed: () => Navigator.pushReplacement(
                  context,
                  AppRoutes.onboarding(const MainShell(isGuest: false)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
