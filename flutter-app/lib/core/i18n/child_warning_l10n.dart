// Traductions des avertissements enfant envoyés en français par le backend
// (poids, allergies, triage de croissance, glissements de bande, PC).
// Utilisé par la liste des enfants et le dossier médical.

import 'package:medcin_app/l10n/app_localizations.dart';

bool isAllergyWarning(String warning) =>
    warning.toLowerCase().contains('allergie') ||
    warning.contains('حساسية');

String localizedChildWarning(AppLocalizations l10n, String warning) {
  final w = warning.trim();
  switch (w) {
    case 'Poids élevé':
      return l10n.medWeightHigh;
    case 'Poids bas':
      return l10n.medWeightLow;
    case 'Allergie sévère':
      return l10n.medAllergySevere;
    case 'Allergie déclarée':
      return l10n.medAllergyDeclared;
    case 'Hyper-croissance':
      return l10n.growthTriageHyperLabel;
    case 'Retard pondéral':
      return l10n.growthTriageWastingLabel;
    case 'Surpoids':
      return l10n.growthTriageOverweightLabel;
    case 'Retard statural — avis médical nécessaire':
      return l10n.growthTriageStaturalNecessaryLabel;
    case 'Retard statural — à surveiller':
      return l10n.growthTriageStaturalWatchLabel;
    case 'Contrôle de la mesure requis':
      return l10n.growthTriageOutlierLabel;
    case 'Alerte PC critique':
      return l10n.growthPcCriticalLabel;
    case 'Alerte PC':
    case 'Glissement PC':
      return l10n.growthPcWarningLabel;
  }

  if (w.startsWith('Périmètre crânien')) {
    return l10n.growthPcWarningMsg;
  }

  final indicators = <String, String>{
    'Poids': l10n.kidWeight,
    'Taille': l10n.kidHeight,
    'IMC': l10n.kidBmi,
    'Périmètre crânien': l10n.kidHeadShort,
  };
  for (final entry in indicators.entries) {
    if (w.startsWith(entry.key) && w.contains('glissement')) {
      return l10n.growthBandShiftMsg(entry.value);
    }
  }

  return warning;
}
