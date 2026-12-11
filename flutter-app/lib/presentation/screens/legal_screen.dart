import 'package:flutter/material.dart';
// Nassreddin — the legal page shares the privacy page's look: dome header,
// white cards, one idea per card.
import 'package:medcin_app/core/theme/app_tokens.dart';
import 'package:medcin_app/presentation/widgets/dome_header.dart';

/// The legal documents reachable from the login screen.
/// Privacy keeps its own screen (`PrivacyPolicyScreen`), which the register
/// form already links to; it is not duplicated here.
enum LegalDoc { terms }

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;

  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    assert(doc == LegalDoc.terms);
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(children: [
        const DomeHeader(
          title: 'Conditions générales',
          subtitle: 'Les règles d\'utilisation de l\'application',
          showBack: true,
        ),
        Expanded(
            child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            ..._sections.map((s) => _section(s.title, s.body)),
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

const List<_LegalSection> _sections = [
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
      '5. Paiement',
      'Les tarifs sont affichés en dirhams (MAD), taxes comprises, sur la page de chaque '
          'formule, consultation ou atelier avant tout paiement.\n'
          'Le règlement se fait par carte bancaire via la plateforme sécurisée CMI. Chaque '
          'paiement est unique : aucun prélèvement automatique et aucun renouvellement sans '
          'votre accord.\n'
          'L\'application ne stocke jamais vos numéros de carte.'),
  _LegalSection(
      '6. Rétractation et remboursement',
      'Conformément à la loi 31-08 sur la protection du consommateur, vous disposez d\'un '
          'délai de 7 jours pour vous rétracter. Ce délai ne s\'applique plus lorsque vous '
          'demandez l\'accès immédiat au contenu numérique et que celui-ci a commencé.\n'
          'Si un atelier est annulé par nos soins, il est remboursé intégralement.\n'
          'Toute demande : support@medcin.ma.'),
  _LegalSection(
      '7. Urgences médicales',
      'L\'application n\'est pas un service d\'urgence. En cas de danger immédiat pour votre '
          'enfant, contactez le SAMU (141) ou rendez-vous aux urgences les plus proches.'),
  _LegalSection(
      '8. Engagements d\'usage',
      'Vous vous engagez à ne pas publier de contenu injurieux, illégal ou contraire au '
          'secret médical, notamment pendant les lives, et à respecter les autres familles et '
          'les professionnels de santé.\n'
          'Tout manquement peut entraîner la suspension du compte.'),
  _LegalSection(
      '9. Propriété intellectuelle',
      'Les vidéos, guides, fiches et textes de l\'application sont protégés. Ils sont '
          'réservés à un usage personnel et familial : toute reproduction, revente ou '
          'diffusion publique est interdite.'),
  _LegalSection(
      '10. Responsabilité',
      'Les informations fournies sont éducatives et générales : elles ne constituent pas '
          'une prescription. Les décisions médicales concernant votre enfant relèvent du '
          'médecin qui le suit.'),
  _LegalSection(
      '11. Suspension et résiliation',
      'Vous pouvez supprimer votre compte à tout moment depuis votre profil. Nous pouvons '
          'suspendre un compte en cas de non-respect des présentes conditions ou d\'impayé.'),
  _LegalSection(
      '12. Droit applicable et contact',
      'Ces conditions sont soumises au droit marocain. Pour toute question : '
          'support@medcin.ma.'),
];
