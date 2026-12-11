import 'package:medcin_app/data/services/legal_service.dart';

/// Texts bundled with the app. They are shown until the doctor saves an
/// edited version from the dashboard, and again if the phone is offline with
/// no cached copy.
class LegalDefaults {
  static const LegalDocument terms = LegalDocument(
    slug: 'terms',
    title: 'Conditions générales',
    subtitle: 'Les règles d\'utilisation de l\'application',
    body: '''
## 1. Objet
L'application accompagne les familles dans le suivi de la santé des enfants : dossier médical numérique, vaccinations, courbes de croissance, rendez-vous, lives, ateliers et contenus éducatifs.
Elle ne remplace ni un diagnostic ni une consultation en présentiel.

## 2. Compte
La création d'un compte est réservée aux personnes majeures, parents ou tuteurs légaux. Vous vous engagez à fournir des informations exactes et à garder votre mot de passe confidentiel.
Un compte est strictement personnel : ne le partagez pas.

## 3. Formules
Free : accès aux contenus gratuits.
Family : vidéos et guides exclusifs, 2 lives par mois, dossier médical complet.
Family Plus : tout Family, 4 lives par mois, chat avec les médecins et coaching individuel.
Les formules sont souscrites pour la durée choisie : 1, 3 ou 12 mois.

## 4. Consultations et ateliers
Le pack consultation comprend un échange vidéo de 15 minutes, une ordonnance et un suivi écrit pendant 1 semaine.
Les ateliers thématiques sont des sessions de groupe d'environ 60 minutes. Les places sont confirmées après paiement.

## 5. Paiement
Les tarifs sont affichés en dirhams (MAD), taxes comprises, sur la page de chaque formule, consultation ou atelier avant tout paiement.
Le règlement se fait par carte bancaire via la plateforme sécurisée CMI. Chaque paiement est unique : aucun prélèvement automatique et aucun renouvellement sans votre accord.
L'application ne stocke jamais vos numéros de carte.

## 6. Rétractation et remboursement
Conformément à la loi 31-08 sur la protection du consommateur, vous disposez d'un délai de 7 jours pour vous rétracter. Ce délai ne s'applique plus lorsque vous demandez l'accès immédiat au contenu numérique et que celui-ci a commencé.
Si un atelier est annulé par nos soins, il est remboursé intégralement.
Toute demande : support@medcin.ma.

## 7. Urgences médicales
L'application n'est pas un service d'urgence. En cas de danger immédiat pour votre enfant, contactez le SAMU (141) ou rendez-vous aux urgences les plus proches.

## 8. Engagements d'usage
Vous vous engagez à ne pas publier de contenu injurieux, illégal ou contraire au secret médical, notamment pendant les lives, et à respecter les autres familles et les professionnels de santé.
Tout manquement peut entraîner la suspension du compte.

## 9. Propriété intellectuelle
Les vidéos, guides, fiches et textes de l'application sont protégés. Ils sont réservés à un usage personnel et familial : toute reproduction, revente ou diffusion publique est interdite.

## 10. Responsabilité
Les informations fournies sont éducatives et générales : elles ne constituent pas une prescription. Les décisions médicales concernant votre enfant relèvent du médecin qui le suit.

## 11. Suspension et résiliation
Vous pouvez supprimer votre compte à tout moment depuis votre profil. Nous pouvons suspendre un compte en cas de non-respect des présentes conditions ou d'impayé.

## 12. Droit applicable et contact
Ces conditions sont soumises au droit marocain. Pour toute question : support@medcin.ma.
''',
  );

  static const LegalDocument privacy = LegalDocument(
    slug: 'privacy',
    title: 'Politique de confidentialité',
    subtitle: 'Politique de protection de vos données',
    body: '''
## 1. Qui sommes-nous ?
L'application est un espace médical familial permettant de suivre la santé de vos enfants : profils enfants, rendez-vous, vaccinations, courbes de croissance, documents médicaux, vidéos éducatives, consultations et abonnements.

## 2. Données collectées
Nous collectons uniquement les données nécessaires au bon fonctionnement du service :
Identité : nom, email et mot de passe (chiffré).
Données de santé déclarées : informations santé des enfants (vaccinations, mesures de croissance, documents médicaux) que vous nous transmettez volontairement.
Données d'utilisation : échanges avec le service client et préférences de navigation.

## 3. Finalités du traitement
Vos données sont utilisées pour :
Créer et gérer votre compte.
Assurer le suivi médical de vos enfants (carnet de santé numérique).
Gérer vos abonnements et facturations.
Vous envoyer des notifications liées à votre activité.
Améliorer nos services et notre expérience utilisateur.

## 4. Base légale
Le traitement de vos données repose sur :
Votre consentement lors de la création du compte.
L'exécution du contrat de service que vous acceptez en vous inscrivant.

## 5. Conservation des données
Vos données sont conservées aussi longtemps que nécessaire à la fourniture du service. À la suppression de votre compte, vos données sont supprimées ou anonymisées dans un délai maximal de 30 jours, sauf obligation légale contraire.

## 6. Partage des données
Vos données ne sont jamais vendues à des tiers. Elles peuvent être partagées uniquement avec des prestataires techniques (hébergement, paiement, notifications) agissant sous notre contrôle et dans le respect de la confidentialité.

## 7. Sécurité
Nous mettons en œuvre des mesures techniques et organisationnelles pour protéger vos données : chiffrement des mots de passe, connexion sécurisée (HTTPS), contrôle d'accès strict et audits réguliers.

## 8. Vos droits
Conformément à la loi 09-08 (Maroc) et au RGPD (UE), vous disposez des droits suivants :
Droit d'accès, de rectification et d'effacement.
Droit à la portabilité de vos données.
Droit d'opposition ou de limitation du traitement.
Droit de retirer votre consentement à tout moment.

## 9. Contact
Pour toute question ou demande relative à vos données personnelles, contactez-nous à : support@medcin.ma.

## 10. Modifications
La présente politique peut être mise à jour. Toute modification significative vous sera notifiée via l'application.
''',
  );
}
