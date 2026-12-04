part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 117 — LANGUAGE SETTINGS
// ═══════════════════════════════════════════════════════════════════════════════

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('language'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 16),
              Icon(Icons.language_rounded, size: 64, color: AppColors.ember),
              const SizedBox(height: 14),
              Text(
                'Choose Language',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText),
              ),
              const SizedBox(height: 8),
              Text(
                'Select the language for the YO Deliver interface.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 28),
              ...LanguagePreference.values.map((lang) {
                final selected = profile.language == lang;
                return GestureDetector(
                  onTap: () => ProfileService.instance.setLanguage(lang),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.ember.withValues(alpha: 0.1) : AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? AppColors.ember : AppColors.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: selected ? AppColors.ember : AppColors.ember.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              lang.code,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                color: selected ? AppColors.pureWhite : AppColors.ember,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: selected ? AppColors.ember : AppColors.primaryText,
                                ),
                              ),
                              Text(
                                lang.nativeName,
                                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Icon(Icons.check_circle_rounded, color: AppColors.ember, size: 26),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.ember.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.ember, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Language changes take effect immediately on supported screens.',
                        style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
