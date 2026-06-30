// lib/l10n/l10n.dart
// Helper to access AppLocalizations easily in widgets.
// Usage: context.l10n.someKey  OR  AppLocalizations.of(context)!.someKey

export 'app_localizations.dart';

import 'package:flutter/material.dart';
import 'app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
