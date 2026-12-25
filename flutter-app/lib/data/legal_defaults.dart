import 'package:medcin_app/core/i18n/l10n_ext.dart';
import 'package:medcin_app/data/services/legal_service.dart';

/// Texts bundled with the app. They are shown until the doctor saves an
/// edited version from the dashboard, and again if the phone is offline with
/// no cached copy.
// Nassreddin — getters instead of const: the bundled text follows the app
// language (French / Arabic). The French wording is unchanged (app_fr.arb).
class LegalDefaults {
  static LegalDocument get terms => LegalDocument(
        slug: 'terms',
        title: appL10n.termsLink,
        subtitle: appL10n.cntTermsSubtitle,
        body: appL10n.cntTermsBody,
      );

  static LegalDocument get privacy => LegalDocument(
        slug: 'privacy',
        title: appL10n.privacyPolicy,
        subtitle: appL10n.cntPrivacySubtitle,
        body: appL10n.cntPrivacyBody,
      );
}
