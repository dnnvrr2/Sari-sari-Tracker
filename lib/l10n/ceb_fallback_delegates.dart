import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Fallback delegates for Cebuano / Bisaya (`Locale('ceb')`).
///
/// Flutter's built-in `GlobalMaterialLocalizations`, `GlobalCupertinoLocalizations`,
/// and `GlobalWidgetsLocalizations` do not include `ceb`. Without these delegates,
/// setting `MaterialApp.locale` to `Locale('ceb')` throws when Material widgets
/// (such as dialogs, date pickers, or tooltips) look up localizations.
class CebMaterialLocalizations extends DefaultMaterialLocalizations {
  const CebMaterialLocalizations();

  @override
  String get okButtonLabel => 'OK';

  @override
  String get cancelButtonLabel => 'KANSELA';

  @override
  String get closeButtonLabel => 'SIRAD-I';

  @override
  String get closeButtonTooltip => 'Sirad-i';

  @override
  String get backButtonTooltip => 'Balik';

  @override
  String get searchFieldLabel => 'Pangita';

  @override
  String get saveButtonLabel => 'SAVE';

  @override
  String get deleteButtonTooltip => 'Papasa';

  @override
  String get datePickerHelpText => 'PILI OG PETSA';

  @override
  String get dateRangePickerHelpText => 'PILI OG MGA PETSA';

  @override
  String get selectAllButtonLabel => 'Pilia tanan';

  @override
  String get copyButtonLabel => 'Kopyaha';

  @override
  String get cutButtonLabel => 'Putla';

  @override
  String get pasteButtonLabel => 'I-paste';

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _CebMaterialLocalizationsDelegate();
}

class _CebMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _CebMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ceb';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return SynchronousFuture<MaterialLocalizations>(
      const CebMaterialLocalizations(),
    );
  }

  @override
  bool shouldReload(_CebMaterialLocalizationsDelegate old) => false;
}

class CebCupertinoLocalizations extends DefaultCupertinoLocalizations {
  const CebCupertinoLocalizations();

  @override
  String get alertDialogLabel => 'Pahibalo';

  @override
  String get copyButtonLabel => 'Kopyaha';

  @override
  String get cutButtonLabel => 'Putla';

  @override
  String get pasteButtonLabel => 'I-paste';

  @override
  String get selectAllButtonLabel => 'Pilia tanan';

  @override
  String get searchTextFieldPlaceholderLabel => 'Pangita';

  static const LocalizationsDelegate<CupertinoLocalizations> delegate =
      _CebCupertinoLocalizationsDelegate();
}

class _CebCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CebCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ceb';

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return SynchronousFuture<CupertinoLocalizations>(
      const CebCupertinoLocalizations(),
    );
  }

  @override
  bool shouldReload(_CebCupertinoLocalizationsDelegate old) => false;
}

class CebWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const CebWidgetsLocalizations();

  static const LocalizationsDelegate<WidgetsLocalizations> delegate =
      _CebWidgetsLocalizationsDelegate();
}

class _CebWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _CebWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ceb';

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    return SynchronousFuture<WidgetsLocalizations>(
      const CebWidgetsLocalizations(),
    );
  }

  @override
  bool shouldReload(_CebWidgetsLocalizationsDelegate old) => false;
}
