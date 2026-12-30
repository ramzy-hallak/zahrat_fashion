import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'locale_cubit.dart';

// قائمة اختيار اللغة بتطلع من تحت الشاشة
Future<void> showLanguageMenu(BuildContext context) async {
  final localeCubit = context.read<LocaleCubit>();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final isArabic = localeCubit.isArabic;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isArabic ? 'اختر اللغة' : 'Choose language',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _LanguageOption(
                label: 'العربية',
                selected: isArabic,
                onTap: () {
                  localeCubit.setLocale('ar');
                  Navigator.of(sheetContext).pop();
                },
              ),
              const SizedBox(height: 10),
              _LanguageOption(
                label: 'English',
                selected: !isArabic,
                onTap: () {
                  localeCubit.setLocale('en');
                  Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: selected
          ? primary.withValues(alpha: 0.08)
          : Theme.of(context).colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(Icons.language, size: 20, color: primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: primary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// زر اللغة الحالي، بيفتح القائمة السفلية عند الضغط
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleCubit>().isArabic;
    return OutlinedButton.icon(
      onPressed: () => showLanguageMenu(context),
      icon: const Icon(Icons.language, size: 19),
      label: Text(isArabic ? 'العربية' : 'English'),
    );
  }
}
