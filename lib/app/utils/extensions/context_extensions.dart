import 'package:flutter/material.dart';
import '../manager/localization_manager.dart';

extension ContextExtensions on BuildContext {
  String tr(String key) {
    return LocalizationManager.of(this)?.translate(key) ?? key;
  }
  
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  Size get screenSize => MediaQuery.of(this).size;
}
