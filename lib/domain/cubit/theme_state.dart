part of 'theme_cubit.dart';

abstract class ThemeState {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);
}

class ChangeThemeState extends ThemeState {
  const ChangeThemeState(ThemeMode themeMode) : super(themeMode);
}
