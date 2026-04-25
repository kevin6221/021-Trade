import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LocalizationManager {
  final Locale locale;
  static Map<String, String>? _localizedStrings;

  LocalizationManager(this.locale);

  static LocalizationManager? of(BuildContext context) {
    return Localizations.of<LocalizationManager>(context, LocalizationManager);
  }

  static const LocalizationsDelegate<LocalizationManager> delegate = _LocalizationDelegate();

  Future<void> load() async {
    String jsonString = await rootBundle.loadString('assets/lang/${locale.languageCode}.json');
    Map<String, dynamic> jsonMap = json.decode(jsonString);
    _localizedStrings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
  }

  String translate(String key) {
    return _localizedStrings?[key] ?? key;
  }
}

class _LocalizationDelegate extends LocalizationsDelegate<LocalizationManager> {
  const _LocalizationDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hi'].contains(locale.languageCode);
  }

  @override
  Future<LocalizationManager> load(Locale locale) async {
    LocalizationManager localization = LocalizationManager(locale);
    await localization.load();
    return localization;
  }

  @override
  bool shouldReload(_LocalizationDelegate old) => false;
}
