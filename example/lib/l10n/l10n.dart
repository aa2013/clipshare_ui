import 'dart:ui';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// 当前生效的翻译对象，由示例应用在语言切换时更新。
/// Active translations, updated by the example app when the language switches.
AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

/// 示例应用支持的语言。
/// Languages supported by the example app.
const List<Locale> exampleSupportedLocales = [
  Locale('zh'),
  Locale('en'),
];
