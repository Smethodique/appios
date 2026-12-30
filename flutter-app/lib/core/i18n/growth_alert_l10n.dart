// Traductions des alertes de croissance (triage OMS, alertes PC, niveaux).
// Partagé entre l'écran de croissance et l'écran des notifications pour que
// les codes bruts du backend n'apparaissent jamais tels quels à l'écran.

import 'package:medcin_app/l10n/app_localizations.dart';

String? growthTriageLabel(AppLocalizations l10n, String code) {
  switch (code) {
    case 'hyper_croissance':
      return l10n.growthTriageHyperLabel;
    case 'retard_statural_necessaire':
      return l10n.growthTriageStaturalNecessaryLabel;
    case 'retard_ponderal':
      return l10n.growthTriageWastingLabel;
    case 'surpoids':
      return l10n.growthTriageOverweightLabel;
    case 'retard_statural_preferable':
      return l10n.growthTriageStaturalWatchLabel;
    case 'outlier_recheck':
      return l10n.growthTriageOutlierLabel;
    default:
      return null;
  }
}

String? growthTriageMessage(AppLocalizations l10n, String code) {
  switch (code) {
    case 'hyper_croissance':
      return l10n.growthTriageHyperMsg;
    case 'retard_statural_necessaire':
      return l10n.growthTriageStaturalNecessaryMsg;
    case 'retard_ponderal':
      return l10n.growthTriageWastingMsg;
    case 'surpoids':
      return l10n.growthTriageOverweightMsg;
    case 'retard_statural_preferable':
      return l10n.growthTriageStaturalWatchMsg;
    case 'outlier_recheck':
      return l10n.growthTriageOutlierMsg;
    default:
      return null;
  }
}

String? growthLevelLabel(AppLocalizations l10n, String? level) {
  switch (level) {
    case 'critical':
      return l10n.growthLevelCritical;
    case 'required':
      return l10n.growthLevelRequired;
    case 'warning':
      return l10n.growthLevelWarning;
    case 'advised':
      return l10n.growthLevelAdvised;
    case 'normal':
      return l10n.growthLevelNormal;
    default:
      return null;
  }
}

/// Localized title/body for a growth notification, or null when the payload
/// has no usable structured data (caller then keeps the server text).
({String title, String body})? localizedGrowthNotification(
  AppLocalizations l10n, {
  required Map<String, dynamic> data,
  required String fallbackTitle,
  required String fallbackBody,
}) {
  final code = data['code']?.toString() ?? '';
  final label = growthTriageLabel(l10n, code);
  if (label == null) return null;
  final message = growthTriageMessage(l10n, code) ?? fallbackBody;
  final childName = data['child_name']?.toString().trim() ?? '';
  final body = childName.isEmpty
      ? message
      : l10n.growthNotifBody(childName, message);
  final levelLabel = growthLevelLabel(l10n, data['level']?.toString());
  return (
    title: levelLabel == null ? label : '$label · $levelLabel',
    body: body,
  );
}
