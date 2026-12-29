import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('ar'));

  bool get isArabic => state.languageCode == 'ar';

  void toggle() {
    emit(isArabic ? const Locale('en') : const Locale('ar'));
  }

  void setLocale(String languageCode) {
    emit(Locale(languageCode));
  }
}

// اختصار للترجمة: context.tr('المنتجات', 'Products')
extension Tr on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String ar, String en) => isArabic ? ar : en;
}
