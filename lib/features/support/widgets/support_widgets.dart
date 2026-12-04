part of '../../../app/app.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({
    required this.title,
    required this.child,
    super.key,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      title: Text(title),
      actions: actions,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primaryTextColor,
    ),
    body: SafeArea(child: child),
  );
}

class SupportSectionTitle extends StatelessWidget {
  const SupportSectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryTextColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class SupportCard extends StatelessWidget {
  const SupportCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.cardSurface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    ),
  );
}

class SupportCategoryChip extends StatelessWidget {
  const SupportCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: AppColors.primary,
    backgroundColor: AppColors.unselectedChip,
    side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    labelStyle: TextStyle(
      color: AppColors.primaryTextColor,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    ),
    showCheckmark: false,
  );
}

class ComplaintStatusBadge extends StatelessWidget {
  const ComplaintStatusBadge(this.status, {super.key});
  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ComplaintStatus.submitted => AppColors.primary,
      ComplaintStatus.underReview => AppColors.rating,
      ComplaintStatus.inProgress => AppColors.logoOrange,
      ComplaintStatus.resolved => const Color(0xFF31C48D),
      ComplaintStatus.closed => AppColors.mutedText,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class SupportEmptyState extends StatelessWidget {
  const SupportEmptyState({
    required this.icon,
    required this.title,
    required this.description,
    super.key,
    this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
    child: Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: AppColors.unselectedChip,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 34, color: AppColors.primary),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.secondaryTextColor,
            height: 1.45,
          ),
        ),
        if (action != null) ...[const SizedBox(height: 20), action!],
      ],
    ),
  );
}

Widget supportSearchField({
  required TextEditingController controller,
  required ValueChanged<String> onChanged,
  String hint = 'Search help articles',
}) => TextField(
  controller: controller,
  onChanged: onChanged,
  style: const TextStyle(color: AppColors.primaryTextColor),
  decoration: InputDecoration(
    hintText: hint,
    prefixIcon: const Icon(Icons.search_rounded),
    suffixIcon: controller.text.isEmpty
        ? null
        : IconButton(
            tooltip: 'Clear search',
            onPressed: () {
              controller.clear();
              onChanged('');
            },
            icon: const Icon(Icons.close_rounded),
          ),
    filled: true,
    fillColor: AppColors.inputBackground,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border),
    ),
  ),
);

String supportDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_supportMonth(date.month)} ${date.year}';

String supportTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String _supportMonth(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][month - 1];
