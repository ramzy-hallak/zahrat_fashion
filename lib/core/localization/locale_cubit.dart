import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('ar')) {
    _loadSaved();
  }

  bool get isArabic => state.languageCode == 'ar';

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('language_code');
    if (saved != null && saved != state.languageCode) {
      emit(Locale(saved));
    }
  }

  void toggle() {
    setLocale(isArabic ? 'en' : 'ar');
  }

  Future<void> setLocale(String languageCode) async {
    emit(Locale(languageCode));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);
  }
}

// اختصار للترجمة: context.tr('المنتجات', 'Products')
extension Tr on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String ar, String en) => isArabic ? ar : en;
}
