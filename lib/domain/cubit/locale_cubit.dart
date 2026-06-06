import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const ChangeLocaleState(Locale('ar')));

  Future<void> getSavedLanguage() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final cachedLanguageCode = sharedPreferences.getString('LOCALE');
    if (cachedLanguageCode != null) {
      emit(ChangeLocaleState(Locale(cachedLanguageCode)));
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString('LOCALE', languageCode);
    emit(ChangeLocaleState(Locale(languageCode)));
  }
}
