import 'package:flutter/material.dart';
// Nassreddin — the legal pages share the privacy page's look: dome header,
// white cards, one idea per card.
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

/// The legal documents reachable from the login and register screens.
/// Privacy keeps its own screen (`PrivacyPolicyScreen`), which the register
/// form already links to; it is not duplicated here.
enum LegalDoc { terms, payment, notice }

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;

  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    final content = _contentFor(doc);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(children: [
        DomeHeader(
          title: content.title,
          subtitle: content.subtitle,
          showBack: true,
        ),
        Expanded(
            child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            ...content.sections.map((s) => _section(s.title, s.body)),
            const SizedBox(height: 4),
            const Text(
              'Dernière mise à jour : décembre 2026',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        )),
      ]),
    );
  }

  Widget _section(String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: AppColors.forest.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: AppColors.sageText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.55)),
        ],
      ),
    );
  }
}

class _LegalSection {
  final String title;
  final String body;
  const _LegalSection(this.title, this.body);
}

class _LegalContent {
  final String title;
  final String subtitle;
  final List<_LegalSection> sections;
  const _LegalContent(this.title, this.subtitle, this.sections);
}

_LegalContent _contentFor(LegalDoc doc) {
  switch (doc) {
    case LegalDoc.terms:
      return const _LegalContent(
        'Conditions générales',
        'Les règles d\'utilisation de l\'application',
        [
          _LegalSection(
              '1. Objet',
              'L\'application accompagne les familles dans le suivi de la santé des enfants : '
                  'dossier médical numérique, vaccinations, courbes de croissance, rendez-vous, lives, '
                  'ateliers et contenus éducatifs.\n'
                  'Elle ne remplace ni un diagnostic ni une consultation en présentiel.'),
          _LegalSection(
              '2. Compte',
              'La création d\'un compte est réservée aux personnes majeures, parents ou tuteurs '
                  'légaux. Vous vous engagez à fournir des informations exactes et à garder votre mot '
                  'de passe confidentiel.\n'
                  'Un compte est strictement personnel : ne le partagez pas.'),
          _LegalSection(
              '3. Formules',
              'Free : accès aux contenus gratuits.\n'
                  'Family : vidéos et guides exclusifs, 2 lives par mois, dossier médical complet.\n'
                  'Family Plus : tout Family, 4 lives par mois, chat avec les médecins et coaching '
                  'individuel.\n'
                  'Les formules sont souscrites pour la durée choisie : 1, 3 ou 12 mois.'),
          _LegalSection(
              '4. Consultations et ateliers',
              'Le pack consultation comprend un échange vidéo de 15 minutes, une ordonnance et un '
                  'suivi écrit pendant 1 semaine.\n'
                  'Les ateliers thématiques sont des sessions de groupe d\'environ 60 minutes. Les '
                  'places sont confirmées après paiement.'),
          _LegalSection(
              '5. Urgences médicales',
              'L\'application n\'est pas un service d\'urgence. En cas de danger immédiat pour votre '
                  'enfant, contactez le SAMU (141) ou rendez-vous aux urgences les plus proches.'),
          _LegalSection(
              '6. Engagements d\'usage',
              'Vous vous engagez à ne pas publier de contenu injurieux, illégal ou contraire au '
                  'secret médical, notamment pendant les lives, et à respecter les autres familles et '
                  'les professionnels de santé.\n'
                  'Tout manquement peut entraîner la suspension du compte.'),
          _LegalSection(
              '7. Propriété intellectuelle',
              'Les vidéos, guides, fiches et textes de l\'application sont protégés. Ils sont '
                  'réservés à un usage personnel et familial : toute reproduction, revente ou '
                  'diffusion publique est interdite.'),
          _LegalSection(
              '8. Responsabilité',
              'Les informations fournies sont éducatives et générales : elles ne constituent pas '
                  'une prescription. Les décisions médicales concernant votre enfant relèvent du '
                  'médecin qui le suit.'),
          _LegalSection(
              '9. Suspension et résiliation',
              'Vous pouvez supprimer votre compte à tout moment depuis votre profil. Nous pouvons '
                  'suspendre un compte en cas de non-respect des présentes conditions ou d\'impayé.'),
          _LegalSection(
              '10. Droit applicable et contact',
              'Ces conditions sont soumises au droit marocain. Pour toute question : '
                  'support@medcin.ma.'),
        ],
      );

    case LegalDoc.payment:
      return const _LegalContent(
        'Paiement & abonnement',
        'Tarifs, moyens de paiement et remboursements',
        [
          _LegalSection(
              '1. Prix',
              'Tous les prix sont affichés en dirhams (MAD), taxes comprises.\n'
                  'Family : 100 MAD (1 mois), 250 MAD (3 mois), 600 MAD (1 an).\n'
                  'Family Plus : 150 MAD (1 mois), 350 MAD (3 mois), 900 MAD (1 an).\n'
                  'Consultation : 500 MAD. Ateliers : le prix est affiché sur chaque atelier.'),
          _LegalSection(
              '2. Moyens de paiement',
              'Le paiement se fait par carte bancaire via la plateforme sécurisée CMI, avec '
                  'authentification 3-D Secure.\n'
                  'L\'application ne stocke jamais vos numéros de carte.'),
          _LegalSection(
              '3. Paiement unique, sans reconduction',
              'Chaque paiement correspond à une période ou à une prestation précise. Aucun '
                  'prélèvement automatique : à l\'expiration, l\'accès s\'arrête et le renouvellement '
                  'reste un choix manuel.'),
          _LegalSection(
              '4. Confirmation de la commande',
              'L\'accès est ouvert dès que la banque confirme le paiement. Si la confirmation '
                  'tarde, l\'écran de paiement affiche le statut et l\'accès s\'active automatiquement '
                  'à la confirmation.'),
          _LegalSection(
              '5. Factures',
              'Une facture est disponible pour chaque paiement depuis l\'application, ou sur '
                  'simple demande à support@medcin.ma.'),
          _LegalSection(
              '6. Rétractation et remboursement',
              'Conformément à la loi 31-08 sur la protection du consommateur, vous disposez d\'un '
                  'délai de 7 jours pour vous rétracter.\n'
                  'Ce délai ne s\'applique plus lorsque vous demandez l\'accès immédiat au contenu '
                  'numérique et que celui-ci a commencé.\n'
                  'Si un atelier est annulé par nos soins, il est remboursé intégralement.\n'
                  'Toute demande : support@medcin.ma.'),
          _LegalSection(
              '7. Échec ou double paiement',
              'Un paiement refusé ne donne lieu à aucun accès et à aucun débit.\n'
                  'En cas de double débit constaté, écrivez-nous avec la référence du paiement : la '
                  'régularisation intervient sous 7 jours ouvrés.'),
          _LegalSection(
              '8. Sécurité',
              'Les échanges sont chiffrés (HTTPS) et chaque paiement est vérifié côté serveur avant '
                  'l\'ouverture de l\'accès.'),
        ],
      );

    case LegalDoc.notice:
      return const _LegalContent(
        'Mentions légales',
        'Éditeur, contact et hébergement',
        [
          _LegalSection(
              '1. Éditeur',
              'L\'application est éditée par le cabinet du Dr Imane El Makhloufi, médecin, au '
                  'Maroc. Les informations d\'immatriculation et l\'adresse du cabinet sont '
                  'communiquées sur demande.'),
          _LegalSection(
              '2. Directeur de la publication', 'Dr Imane El Makhloufi.'),
          _LegalSection('3. Contact',
              'support@medcin.ma — réponse sous 48 heures ouvrées.'),
          _LegalSection(
              '4. Hébergement',
              'L\'application et son interface web sont hébergées sur des serveurs professionnels '
                  'sécurisés. Le détail de l\'hébergeur est communiqué sur demande.'),
          _LegalSection(
              '5. Données personnelles',
              'Le traitement des données est décrit dans la Politique de confidentialité, '
                  'accessible depuis l\'écran de connexion et le profil.'),
          _LegalSection(
              '6. Propriété intellectuelle',
              'La marque, le logo et l\'ensemble des contenus sont la propriété de leur éditeur. '
                  'Toute reproduction sans autorisation est interdite.'),
        ],
      );
  }
}
