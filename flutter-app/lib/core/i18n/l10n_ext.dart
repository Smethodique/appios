// Nassreddin — new file. Short access to the translated texts:
// `context.l10n.loginButton` instead of `AppLocalizations.of(context).loginButton`.

import 'package:flutter/widgets.dart';
import 'package:medcin_app/core/i18n/locale_controller.dart';
import 'package:medcin_app/l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// For code with no BuildContext (services, validators, models): the texts of
/// the language currently selected in [LocaleController].
AppLocalizations get appL10n =>
    lookupAppLocalizations(LocaleController.instance.locale);
