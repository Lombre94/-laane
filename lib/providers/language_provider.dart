import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class LanguageProvider extends ChangeNotifier {
  String _languageCode = 'fr';

  String get languageCode => _languageCode;
  AppLocalizations get l10n => AppLocalizations(_languageCode);

  void setLanguage(String code) {
    if (_languageCode != code) {
      _languageCode = code;
      notifyListeners();
    }
  }

  void toggle() {
    setLanguage(_languageCode == 'fr' ? 'en' : 'fr');
  }
}
