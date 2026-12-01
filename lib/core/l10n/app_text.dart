import 'package:flutter/widgets.dart';

class AppText {
  AppText(this.locale);
  final String locale;
  bool get isJapanese => locale == 'ja';
  String tr(String english, String japanese) => isJapanese ? japanese : english;
  static AppText of(BuildContext context) =>
      AppText(Localizations.localeOf(context).languageCode);
}
