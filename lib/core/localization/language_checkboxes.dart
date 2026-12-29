import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'locale_cubit.dart';

class LanguageCheckboxes extends StatelessWidget {
  final Color textColor;
  const LanguageCheckboxes({super.key, this.textColor = Colors.black87});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleCubit>().isArabic;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _option(context, 'العربية', 'ar', isArabic),
        const SizedBox(width: 8),
        _option(context, 'English', 'en', !isArabic),
      ],
    );
  }

  Widget _option(
    BuildContext context,
    String label,
    String code,
    bool selected,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.read<LocaleCubit>().setLocale(code),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: selected,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            activeColor: const Color(0xFF6D214F),
            onChanged: (_) => context.read<LocaleCubit>().setLocale(code),
          ),
          Text(label, style: TextStyle(color: textColor)),
        ],
      ),
    );
  }
}
