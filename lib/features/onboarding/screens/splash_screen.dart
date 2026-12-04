part of '../../../app/app.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
    Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        Navigator.of(
          context,
        ).pushReplacement(AppRoutes.onboarding(const LocationScreen()));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(_animation),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const YoLogo(size: 132),
                  const SizedBox(height: 18),
                  const Text(
                    'YO Deliver',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AppColors.deepOrange,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Delicious food. Delivered to you.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondaryText.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
