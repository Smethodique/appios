// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navChild => 'Enfant';

  @override
  String get navSubscription => 'Abonnement';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profil';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSubtitle => 'Langue de l\'application';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Mot de passe';

  @override
  String get emailRequired => 'L\'email est requis.';

  @override
  String get passwordRequired => 'Le mot de passe est requis.';

  @override
  String get invalidEmail => 'Adresse email invalide.';

  @override
  String get passwordMin8 => '8 caractères minimum.';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get sending => 'Envoi...';

  @override
  String get serverConnectionError => 'Erreur de connexion au serveur.';

  @override
  String get networkErrorRetry => 'Erreur de réseau. Réessayez.';

  @override
  String get resendLink => 'Renvoyer le lien';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get termsLink => 'Conditions générales';

  @override
  String get privacyLink => 'Confidentialité';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get loginHeadline => 'Veillons ensemble sur vos enfants';

  @override
  String get loginTagline =>
      'Parce que leur sourire est notre plus beau remède.';

  @override
  String get dataEncrypted => 'Données chiffrées';

  @override
  String get forgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get noAccount => 'Pas de compte ? ';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get checkYourEmail => 'Vérifiez votre email';

  @override
  String get invalidCredentials => 'Identifiants invalides';

  @override
  String get verificationResent =>
      'Email de vérification renvoyé. Vérifiez votre boîte mail.';

  @override
  String get resendVerificationLink => 'Renvoyer le lien de vérification';

  @override
  String get legalAcceptNote =>
      'En vous connectant, vous acceptez nos conditions :';

  @override
  String get doctorSignature => 'Dr Imane El Makhloufi · Pédiatre';

  @override
  String get doctorWelcomeMessage =>
      'Je suis heureuse de veiller sur vos enfants avec vous.';

  @override
  String get nameRequired => 'Le nom est requis.';

  @override
  String get fullNameRequired => 'Indique ton prénom et ton nom complets.';

  @override
  String get confirmPasswordPrompt => 'Confirmez le mot de passe.';

  @override
  String get mustAcceptTerms =>
      'Vous devez accepter les conditions générales et la politique de confidentialité.';

  @override
  String get registerSuccess => 'Inscription réussie ! Vérifiez votre email.';

  @override
  String get registerTitle => 'Créer un compte';

  @override
  String get registerSubtitle => 'Pour suivre la santé de vos enfants';

  @override
  String get fieldFullName => 'Nom complet';

  @override
  String get fieldPasswordMin => 'Mot de passe (8+)';

  @override
  String get fieldConfirmation => 'Confirmation';

  @override
  String get registerButton => 'S\'inscrire';

  @override
  String get alreadyAccount => 'Déjà un compte ? ';

  @override
  String get forgotCodeSent =>
      'Si un compte existe, un code vous a été envoyé par email.';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Entrez votre email pour recevoir un lien de réinitialisation.';

  @override
  String get sendLink => 'Envoyer le lien';

  @override
  String get resetDone => 'Mot de passe réinitialisé. Connectez-vous.';

  @override
  String get resetInvalidCode => 'Code invalide ou expiré. Veuillez réessayer.';

  @override
  String get resetTitle => 'Nouveau mot de passe';

  @override
  String get resetSubtitle =>
      'Entrez le code reçu par email et définissez votre nouveau mot de passe.';

  @override
  String get code4Required => 'Code à 4 chiffres requis';

  @override
  String get fieldNewPassword => 'Nouveau mot de passe';

  @override
  String get fieldConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get resetButton => 'Réinitialiser';

  @override
  String get verifyLinkSent =>
      'Nouveau lien envoyé. Vérifiez votre boîte mail.';

  @override
  String get emailVerifiedSuccess =>
      'Email vérifié avec succès ! Vous pouvez maintenant vous connecter.';

  @override
  String get emailNotVerifiedYet =>
      'Email non vérifié pour le moment. Ouvrez le lien reçu par email.';

  @override
  String get verifyStatusError =>
      'Impossible de vérifier le statut. Réessayez.';

  @override
  String get verifyTitle => 'Vérification email';

  @override
  String get verifyHeadline => 'Confirmez votre adresse';

  @override
  String get verifyLead =>
      'Un lien de vérification vous a été envoyé par email.';

  @override
  String get verifyStepOpen => 'Ouvrez votre boîte mail';

  @override
  String get verifyStepClick => 'Cliquez sur le lien dans l’email envoyé à :';

  @override
  String get verifyHelp =>
      'Après avoir cliqué sur le lien, revenez ici et appuyez sur « J’ai vérifié mon email ». Pensez à vérifier vos spams.';

  @override
  String get verifyDoneButton => 'J\'ai vérifié mon email';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSubtitle => 'Votre compte Dr. imane';

  @override
  String get roleDoctor => 'Médecin';

  @override
  String get messagesTitle => 'Messages';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lus',
      one: '1 non lu',
    );
    return '$_temp0';
  }

  @override
  String get messagesSubtitle => 'Vos échanges avec le cabinet';

  @override
  String get mySubscription => 'Mon abonnement';

  @override
  String get mySubscriptionSubtitle => 'Formules, factures et résiliation';

  @override
  String get logout => 'Déconnexion';

  @override
  String get logoutSubtitle => 'Se déconnecter de cet appareil';

  @override
  String get verificationEmailResent => 'Email de vérification renvoyé.';

  @override
  String get emailNotVerified => 'Email non vérifié';

  @override
  String get emailNotVerifiedBody =>
      'Vérifiez votre adresse email pour profiter de tous les services.';

  @override
  String get verifyNow => 'Vérifier maintenant';

  @override
  String get supportQuestion => 'Un problème ou une question ?';

  @override
  String supportWriteUs(String email) {
    return 'Écrivez-nous à $email';
  }

  @override
  String get greetingDay => 'Bonjour';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String greetingWithName(String hello, String name) {
    return '$hello, $name';
  }

  @override
  String get homeTaglineNoChildren => 'Des conseils fiables, à portée de main.';

  @override
  String howIsChild(String name) {
    return 'Comment va $name aujourd\'hui ?';
  }

  @override
  String howAreChildren(String names) {
    return 'Comment vont $names aujourd\'hui ?';
  }

  @override
  String namesJoin(String first, String last) {
    return '$first et $last';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get tourRdvTitle => 'Prendre rendez-vous';

  @override
  String get tourRdvBody =>
      'Touchez ce bouton pour choisir un créneau libre et réserver en quelques secondes.';

  @override
  String get tourLivesTitle => 'Lives et appels';

  @override
  String get tourLivesBody =>
      'Le point lumineux signale un live en cours. Juste à côté, vos appels vidéo avec le médecin.';

  @override
  String get familyTitle => 'Votre famille';

  @override
  String get tourFamilyBody =>
      'Prochain rendez-vous, vaccins à prévoir et dernière mesure : l\'essentiel de vos enfants en un coup d\'œil. Touchez une ligne pour y aller.';

  @override
  String get workshopsTitle => 'Ateliers thématiques';

  @override
  String get tourWorkshopsBody =>
      'Des sessions en direct que votre médecin ajoute au fil de l\'année. Chaque atelier se réserve séparément, à la date annoncée.';

  @override
  String get premiumTitle => 'Contenu Premium';

  @override
  String get tourPremiumBody =>
      'Vidéos exclusives et guides réservés aux familles abonnées, préparés par votre médecin.';

  @override
  String get publicTitle => 'Contenu public';

  @override
  String get tourPublicBody =>
      'Vidéos et ressources gratuites pour toute la famille, sans abonnement.';

  @override
  String get recentVideos => 'Vidéos récentes';

  @override
  String get tourVideosBody =>
      'Filtrez par thème : les vidéos se mettent à jour instantanément.';

  @override
  String get tourRecordTitle => 'Le carnet de vos enfants';

  @override
  String get tourRecordBody =>
      'Croissance, vaccins, antécédents et documents — un carnet par enfant, toujours à jour.';

  @override
  String get tourPlanTitle => 'Votre formule';

  @override
  String get tourPlanBody =>
      'Gratuit, Family ou Family Plus : débloquez les lives et le contenu quand vous en avez besoin.';

  @override
  String get tourNotifTitle => 'Vos notifications';

  @override
  String get tourNotifBody =>
      'Rappels de rendez-vous, vaccins à prévoir et nouveaux documents arrivent ici.';

  @override
  String get premiumSubtitle =>
      'Vidéos exclusives et ressources pour votre famille';

  @override
  String get publicSubtitle =>
      'Vidéos et ressources gratuites pour votre famille';

  @override
  String get resetAction => 'Réinitialiser';

  @override
  String get searchVideoHint => 'Rechercher une vidéo, un thème…';

  @override
  String get homeBrandTagline => 'Espace médical familial';

  @override
  String get quickLives => 'Lives';

  @override
  String get quickAppointments => 'Rendez-vous';

  @override
  String get quickCalls => 'Appels';

  @override
  String get liveNow => 'En direct';

  @override
  String upcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à venir',
    );
    return '$_temp0';
  }

  @override
  String get workshopsDefaultSubtitle =>
      'Sessions en direct ajoutées par votre médecin';

  @override
  String workshopLiveJoin(String title) {
    return '$title · en cours, rejoignez-le';
  }

  @override
  String get allCategories => 'Toutes';

  @override
  String get retry => 'Réessayer';

  @override
  String get videosLoadError => 'Impossible de charger les vidéos.';

  @override
  String get noVideosTitle => 'Aucune vidéo disponible';

  @override
  String get noVideosBody => 'Les vidéos publiées apparaîtront ici.';

  @override
  String get noVideoFound => 'Aucune vidéo trouvée';

  @override
  String noMatchQuery(String query) {
    return 'Aucune vidéo ne correspond à « $query ». Essayez un autre mot-clé.';
  }

  @override
  String noMatchQueryInTheme(String query, String theme) {
    return 'Aucune vidéo ne correspond à « $query » dans le thème $theme. Essayez un autre mot-clé.';
  }

  @override
  String noVideoInTheme(String theme) {
    return 'Aucune vidéo dans le thème $theme pour le moment.';
  }

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get nextAppointment => 'Prochain rendez-vous';

  @override
  String get noAppointment => 'Aucun rendez‑vous';

  @override
  String get vaccinesLabel => 'Vaccins';

  @override
  String get recordToComplete => 'Carnet à compléter';

  @override
  String get vaccinesUpToDate => 'À jour, rien à prévoir';

  @override
  String vaccinesDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à prévoir',
    );
    return '$_temp0';
  }

  @override
  String get seeRecord => 'Voir le carnet';

  @override
  String get lastMeasure => 'Dernière mesure';

  @override
  String get noMeasureYet => 'Aucune mesure encore';

  @override
  String get addFirstMeasure => 'Ajouter la première';

  @override
  String get unitKg => 'kg';

  @override
  String get unitCm => 'cm';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String searchResults(int count, String query) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos trouvées pour « $query »',
      one: '1 vidéo trouvée pour « $query »',
      zero: 'Aucune vidéo trouvée pour « $query »',
    );
    return '$_temp0';
  }

  @override
  String get clearAction => 'Effacer';

  @override
  String tourStepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get tourSkip => 'Passer';

  @override
  String get tourFinish => 'Terminer';

  @override
  String get tourNext => 'Suivant';

  @override
  String quotedMessage(String text) {
    return '« $text »';
  }

  @override
  String get medDossierLoadError => 'Impossible de charger le dossier médical.';

  @override
  String medGenericError(String error) {
    return 'Une erreur est survenue : $error';
  }

  @override
  String get medWeightHigh => 'Poids élevé';

  @override
  String get medWeightLow => 'Poids bas';

  @override
  String get medAllergySevere => 'Allergie sévère';

  @override
  String get medAllergyDeclared => 'Allergie déclarée';

  @override
  String medDossierTitle(String name) {
    return 'Dossier médical · $name';
  }

  @override
  String get medRefresh => 'Actualiser';

  @override
  String get medDossierUnavailable => 'Dossier indisponible.';

  @override
  String get medAllergies => 'Allergies';

  @override
  String get medAddAllergy => 'Ajouter une allergie';

  @override
  String get medAllergy => 'Allergie';

  @override
  String medSeverityLine(String severity) {
    return 'Sévérité : $severity';
  }

  @override
  String get medAllergyDeleted => 'Allergie supprimée.';

  @override
  String get medNoAllergy => 'Aucune allergie déclarée.';

  @override
  String get medObservations => 'Observations';

  @override
  String get medAddObservation => 'Ajouter une observation';

  @override
  String get medObservationDeleted => 'Observation supprimée.';

  @override
  String get medNoObservation =>
      'Aucune observation. Notez ici ce que vous observez à la maison.';

  @override
  String get medAntecedents => 'Antécédents';

  @override
  String get medAddAntecedent => 'Ajouter un antécédent';

  @override
  String get medAntecedentDeleted => 'Antécédent supprimé.';

  @override
  String get medNoAntecedent => 'Aucun antécédent déclaré.';

  @override
  String get medMeasures => 'Mesures';

  @override
  String get medAddMeasure => 'Ajouter une mesure';

  @override
  String medMeasureWeight(String value) {
    return '$value kg';
  }

  @override
  String medMeasureHeight(String value) {
    return '$value cm';
  }

  @override
  String medMeasureHead(String value) {
    return 'PC $value cm';
  }

  @override
  String medMeasureTemp(String value) {
    return '$value°C';
  }

  @override
  String medTemperatureLine(String value) {
    return 'Température $value°C';
  }

  @override
  String medMeasureSpo2(String value) {
    return 'SpO₂ $value%';
  }

  @override
  String medMeasureBp(String value) {
    return 'TA $value';
  }

  @override
  String get medMeasureDeleted => 'Mesure supprimée.';

  @override
  String get medNoMeasure => 'Aucune mesure enregistrée.';

  @override
  String get medDocuments => 'Documents & ordonnances';

  @override
  String get medAddDocument => 'Ajouter un document';

  @override
  String get medDocument => 'Document';

  @override
  String get medDocumentDeleted => 'Document supprimé.';

  @override
  String get medNoDocument => 'Aucun document ajouté.';

  @override
  String get medConsultationsDoctor => 'Consultations (médecin)';

  @override
  String get medAuthorDoctor => 'Médecin';

  @override
  String get medAuthorParent => 'Parent';

  @override
  String medDoctorName(String name) {
    return 'Dr $name';
  }

  @override
  String medExamLine(String text) {
    return 'Examen : $text';
  }

  @override
  String medDiagnosisLine(String text) {
    return 'Diagnostic : $text';
  }

  @override
  String medPlanLine(String text) {
    return 'Plan : $text';
  }

  @override
  String medMeasuresLine(String text) {
    return 'Mesures : $text';
  }

  @override
  String medPrescriptionLine(String text) {
    return 'Ordonnance : $text';
  }

  @override
  String get medNoConsultation => 'Aucune consultation enregistrée.';

  @override
  String get medPrescriptionsDoctor => 'Ordonnances (médecin)';

  @override
  String get medNoPrescription => 'Aucune ordonnance du médecin.';

  @override
  String get medImage => 'Image';

  @override
  String get medDownloadStarted => 'Téléchargement lancé.';

  @override
  String get medAttentionPoints => 'Points d’attention';

  @override
  String get medParentAntecedents => 'Antécédents familiaux';

  @override
  String get medNoData => 'Aucune donnée.';

  @override
  String get medAdd => 'Ajouter';

  @override
  String get medNotEditable => 'Non modifiable';

  @override
  String get medOpen => 'Ouvrir';

  @override
  String get medEdit => 'Modifier';

  @override
  String get medDelete => 'Supprimer';

  @override
  String get medDeleteConfirmTitle => 'Supprimer cet élément ?';

  @override
  String get medDeleteConfirmBody => 'Cette action est définitive.';

  @override
  String get medCancel => 'Annuler';

  @override
  String get medEditAllergy => 'Modifier l’allergie';

  @override
  String get medAllergyName => 'Nom de l’allergie';

  @override
  String get medSeverity => 'Sévérité';

  @override
  String get medNotesOptional => 'Notes (facultatif)';

  @override
  String get medSave => 'Enregistrer';

  @override
  String get medAllergyAdded => 'Allergie ajoutée.';

  @override
  String get medAllergyUpdated => 'Allergie mise à jour.';

  @override
  String get medEditObservation => 'Modifier observation';

  @override
  String get medEditAntecedent => 'Modifier antécédent';

  @override
  String get medChange => 'Changer';

  @override
  String get medDescription => 'Description';

  @override
  String get medNoteAdded => 'Note ajoutée.';

  @override
  String get medNoteUpdated => 'Note mise à jour.';

  @override
  String get medEditMeasure => 'Modifier la mesure';

  @override
  String get medWeightKg => 'Poids (kg)';

  @override
  String get medHeightCm => 'Taille (cm)';

  @override
  String get medHeadCm => 'Périmètre crânien (cm)';

  @override
  String get medTempC => 'Température (°C)';

  @override
  String get medSpo2 => 'Saturation O₂ (%)';

  @override
  String get medBloodPressure => 'Tension artérielle';

  @override
  String get medMeasureUpdated => 'Mesure mise à jour.';

  @override
  String get medSeverityLow => 'Faible';

  @override
  String get medSeverityModerate => 'Modérée';

  @override
  String get medSeveritySevere => 'Sévère';

  @override
  String get medImageError => 'Impossible d’afficher cette image.';

  @override
  String get medCondNone => 'Aucune';

  @override
  String get medCondHypertension => 'Hypertension (tension)';

  @override
  String get medCondDiabetes => 'Diabète';

  @override
  String get medCondAsthma => 'Asthme';

  @override
  String get medCondHeart => 'Maladie cardiaque';

  @override
  String get medCondCholesterol => 'Cholestérol';

  @override
  String get medCondKidney => 'Maladie rénale';

  @override
  String get medCondCancer => 'Cancer';

  @override
  String get medFamilyNoneError =>
      'Choisis au moins un antécédent ou « Aucune » pour Maman ou Papa.';

  @override
  String get medParentAntecedentsSaved => 'Antécédents familiaux enregistrés.';

  @override
  String get medHistoryEmpty =>
      'Aucun antécédent médical pour le moment.\nLes consultations, ordonnances et allergies apparaîtront ici.';

  @override
  String get medConsultations => 'Consultations';

  @override
  String get medConsultation => 'Consultation';

  @override
  String get medPrescriptions => 'Ordonnances';

  @override
  String get medPrescription => 'Prescription';

  @override
  String get medTreatments => 'Traitements';

  @override
  String get medTreatment => 'Traitement';

  @override
  String get medChildAntecedents => 'Antécédents de l\'enfant';

  @override
  String get medAntecedent => 'Antécédent';

  @override
  String get medObservation => 'Observation';

  @override
  String medDeclaredBy(String author) {
    return 'Déclaré par $author';
  }

  @override
  String get medFamilyHelpEditing =>
      'Choisis Maman ou Papa, puis coche les antécédents présents. Coche « Aucune » si rien.';

  @override
  String get medFamilyHelpSaved =>
      'Antécédents enregistrés pour Maman et Papa.';

  @override
  String get medNoFamilyAntecedent => 'Aucun antécédent familial déclaré.';

  @override
  String get medOtherAntecedentHint => 'Autre antécédent (facultatif)';

  @override
  String get medMother => 'Maman';

  @override
  String get medFather => 'Papa';

  @override
  String get medNotFilled => 'Non renseigné';

  @override
  String get medNoParentAntecedent => 'Aucun antécédent déclaré.';

  @override
  String get medBirthDate => 'Date de naissance';

  @override
  String get medPickFromGallery => 'Choisir depuis la galerie';

  @override
  String get medTakePhoto => 'Prendre une photo';

  @override
  String get medImageLoadError => 'Impossible de charger l’image.';

  @override
  String get medBirthDateRequired => 'Date de naissance requise.';

  @override
  String get medSelectGenderError => 'Sélectionnez le genre.';

  @override
  String get medUpdateError => 'Erreur lors de la mise à jour.';

  @override
  String get medCreateError => 'Erreur lors de la création.';

  @override
  String get medEditChild => 'Modifier l’enfant';

  @override
  String get medNewChild => 'Nouvel enfant';

  @override
  String get medFirstName => 'Prénom';

  @override
  String get medFirstNameRequired => 'Prénom requis';

  @override
  String get medLastName => 'Nom';

  @override
  String get medLastNameRequired => 'Nom requis';

  @override
  String get medSelectDate => 'Sélectionner une date';

  @override
  String get medGender => 'Genre';

  @override
  String get medBoy => 'Garçon';

  @override
  String get medGirl => 'Fille';

  @override
  String get medSelectGender => 'Sélectionner le genre';

  @override
  String get medBloodGroupOptional => 'Groupe sanguin (optionnel)';

  @override
  String get medSelectBloodGroup => 'Sélectionner un groupe';

  @override
  String get medSaving => 'Enregistrement…';

  @override
  String get medCreating => 'Création…';

  @override
  String get medCreateProfile => 'Créer le profil';

  @override
  String get medDoctorValidationRequired => 'Validation par le médecin requise';

  @override
  String get medPhoto => 'Photo';

  @override
  String get kidVaxScheduled => 'Planifiée';

  @override
  String get kidVaxAdministered => 'Administrée';

  @override
  String get kidVaxMissed => 'Manquée';

  @override
  String get kidScheduleDone => 'Fait';

  @override
  String get kidVaccineNotDone => 'Non fait';

  @override
  String get kidVaccineState => 'État du vaccin';

  @override
  String get kidVaccineStateHint => 'Choisis l\'état de ce vaccin';

  @override
  String get kidVaccineDoneHint => 'Vaccin administré';

  @override
  String get kidVaccineNotDoneHint => 'Pas encore fait';

  @override
  String get kidVaccineStateSaved => 'État du vaccin mis à jour';

  @override
  String get kidTapVaccineState =>
      'Appuie sur un vaccin pour changer son état.';

  @override
  String get kidDueThisMonth => 'À faire ce mois-ci';

  @override
  String get kidNothingDueThisMonth => 'Aucun vaccin à faire ce mois-ci.';

  @override
  String get kidScheduleOverdue => 'En retard';

  @override
  String get kidScheduleDue => 'À faire';

  @override
  String get kidScheduleAtBirth => 'À la naissance';

  @override
  String kidScheduleInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count mois',
    );
    return '$_temp0';
  }

  @override
  String get kidDocTypePrescription => 'Ordonnance';

  @override
  String get kidDocTypeAnalysis => 'Analyse';

  @override
  String get kidDocTypeGuide => 'Guide';

  @override
  String get kidDocTypeResource => 'Ressource';

  @override
  String get kidDocTypeDocument => 'Document';

  @override
  String get kidSaveError => 'Erreur lors de l\'enregistrement.';

  @override
  String get kidNewVaccine => 'Nouveau vaccin';

  @override
  String get kidEditVaccine => 'Modifier le vaccin';

  @override
  String get kidVaccineName => 'Nom du vaccin';

  @override
  String get kidNameRequired => 'Nom requis';

  @override
  String get kidStatus => 'Statut';

  @override
  String get kidScheduledDate => 'Date prévue';

  @override
  String get kidAdministeredDate => 'Date administrée';

  @override
  String get kidNoDate => 'Aucune';

  @override
  String get kidSave => 'Enregistrer';

  @override
  String get kidUpdate => 'Mettre à jour';

  @override
  String get kidNewMeasure => 'Nouvelle mesure';

  @override
  String get kidWeightKg => 'Poids (kg)';

  @override
  String get kidHeightCm => 'Taille (cm)';

  @override
  String get kidHeadCm => 'Périmètre crânien (cm)';

  @override
  String get kidTemperatureC => 'Température (°C)';

  @override
  String get kidSpo2Percent => 'Saturation O₂ (%)';

  @override
  String get kidBloodPressure => 'Tension artérielle';

  @override
  String get kidMeasureDate => 'Date de la mesure';

  @override
  String get kidInvalidValue => 'Valeur invalide';

  @override
  String get kidAddMeasure => 'Ajouter une mesure';

  @override
  String get kidWhoNeedsProfile =>
      'Précisez la date de naissance et le genre dans l’édition du profil pour afficher les percentiles OMS.';

  @override
  String get kidNoMeasureBody =>
      'Poids et taille, notés à chaque visite : la courbe de croissance se dessine dès la deuxième mesure.';

  @override
  String get kidAddFirstMeasure => 'Ajouter la première mesure';

  @override
  String get kidNeedTwoMeasures =>
      'Ajoutez au moins 2 mesures pour afficher la courbe de croissance.';

  @override
  String get kidMeasureHistory => 'Historique des mesures';

  @override
  String get kidTemperature => 'Température';

  @override
  String get kidBloodPressureShort => 'Tension';

  @override
  String get kidWeight => 'Poids';

  @override
  String get kidHeight => 'Taille';

  @override
  String get kidHeadCircumference => 'Périmètre crânien';

  @override
  String get kidBmi => 'IMC';

  @override
  String kidMonthsShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String get kidChild => 'Enfant';

  @override
  String get kidWhoPercentiles => 'Percentiles OMS (P3 · P50 · P97)';

  @override
  String get kidP3P97Band => 'Bande P3–P97';

  @override
  String get kidHeadShort => 'PC';

  @override
  String get kidBloodPressureAbbr => 'TA';

  @override
  String get growthAlertTitle => 'Alerte de croissance';

  @override
  String get growthLevelCritical => 'À vérifier rapidement';

  @override
  String get growthLevelRequired => 'Avis médical conseillé';

  @override
  String get growthLevelWarning => 'À surveiller';

  @override
  String get growthLevelAdvised => 'Point de vigilance';

  @override
  String get growthLevelNormal => 'Dans les normes';

  @override
  String get growthTriageHyperLabel => 'Taille nettement au-dessus des courbes';

  @override
  String get growthTriageHyperMsg =>
      'La taille de ton enfant dépasse nettement les courbes de référence. Pas d’inquiétude : montre cette mesure à ton médecin pour la confirmer.';

  @override
  String get growthTriageStaturalNecessaryLabel =>
      'Taille en dessous des courbes';

  @override
  String get growthTriageStaturalNecessaryMsg =>
      'La taille de ton enfant est inférieure aux courbes de référence. Il est conseillé d’en parler à ton médecin.';

  @override
  String get growthTriageWastingLabel => 'Poids en dessous des courbes';

  @override
  String get growthTriageWastingMsg =>
      'Le poids de ton enfant est inférieur aux courbes de référence. Parles-en avec ton médecin.';

  @override
  String get growthTriageOverweightLabel => 'IMC au-dessus des courbes';

  @override
  String get growthTriageOverweightMsg =>
      'L’IMC de ton enfant est supérieur aux courbes de référence. À surveiller avec ton médecin.';

  @override
  String get growthTriageStaturalWatchLabel => 'Taille légèrement en dessous';

  @override
  String get growthTriageStaturalWatchMsg =>
      'La taille de ton enfant est un peu en dessous de la référence. Simple point à surveiller lors du prochain contrôle.';

  @override
  String get growthTriageOutlierLabel => 'Mesure à vérifier';

  @override
  String get growthTriageOutlierMsg =>
      'Cette mesure semble inhabituelle. Vérifie la saisie (taille, poids) avant de la confirmer avec ton médecin.';

  @override
  String get growthPcCriticalLabel => 'Périmètre crânien à vérifier';

  @override
  String get growthPcCriticalMsg =>
      'Le périmètre crânien de ton enfant s’écarte nettement de la référence. Pas d’inquiétude : montre cette mesure à ton médecin.';

  @override
  String get growthPcWarningLabel => 'Périmètre crânien à surveiller';

  @override
  String get growthPcWarningMsg =>
      'Le périmètre crânien de ton enfant s’écarte de la référence. À vérifier avec ton médecin.';

  @override
  String growthNotifBody(String name, String message) {
    return '$name : $message';
  }

  @override
  String growthMeasureOfDate(String date) {
    return 'Mesure du $date';
  }

  @override
  String growthBandShiftMsg(String indicator) {
    return 'Écart inhabituel par rapport à la mesure précédente ($indicator). À vérifier avec ton médecin.';
  }

  @override
  String get kidFilePreviewUnsupported =>
      'Ce type de fichier ne peut pas être prévisualisé.';

  @override
  String kidErrorDetail(String error) {
    return 'Erreur: $error';
  }

  @override
  String get kidDownloadDone => 'Téléchargement terminé.';

  @override
  String kidDownloadFailed(String error) {
    return 'Téléchargement impossible : $error';
  }

  @override
  String get kidAddDocument => 'Ajouter un document';

  @override
  String get kidNoDocuments => 'Aucun document';

  @override
  String get kidNoDocumentsBody =>
      'Ordonnances, analyses, comptes rendus : gardez-les ici, à portée de main pendant les consultations.';

  @override
  String get kidDownload => 'Télécharger';

  @override
  String get kidAddVaccine => 'Ajouter un vaccin';

  @override
  String get kidRecommendedVaccines => 'Vaccins recommandés';

  @override
  String get kidNoVaccines => 'Aucun vaccin enregistré';

  @override
  String get kidNoVaccinesBody =>
      'Notez les vaccins faits et à venir : vous recevrez un rappel avant chaque échéance.';

  @override
  String get kidAlreadyGiven => 'Déjà administrés';

  @override
  String get kidDoctorRecord => 'Dossier du médecin';

  @override
  String kidAgeDueOn(String age, String date) {
    return '$age · dû le $date';
  }

  @override
  String kidTotalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
    );
    return '$_temp0';
  }

  @override
  String kidAgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String kidAgeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
    );
    return '$_temp0';
  }

  @override
  String kidAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get kidOneRecordPerChild => 'Un carnet par enfant';

  @override
  String kidRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carnets',
      one: '1 carnet',
    );
    return '$_temp0';
  }

  @override
  String get kidMyChildren => 'Mes enfants';

  @override
  String get kidNoChildren =>
      'Aucun enfant pour le moment.\nAjoutez votre premier profil enfant.';

  @override
  String get kidValidated => 'Validé';

  @override
  String get kidPending => 'En attente';

  @override
  String get kidAddChild => 'Ajouter un enfant';

  @override
  String get kidCreateRecord => 'Créer un nouveau carnet';

  @override
  String get kidPickFileFirst =>
      'Sélectionnez d\'abord un fichier ou une photo.';

  @override
  String get kidTitleRequired => 'Titre requis.';

  @override
  String kidUploadError(String error) {
    return 'Erreur lors de l\'envoi : $error';
  }

  @override
  String get kidPhoto => 'Photo';

  @override
  String get kidFile => 'Fichier';

  @override
  String get kidSourcePhoto => 'photo';

  @override
  String get kidSourceFile => 'fichier';

  @override
  String get kidDocumentType => 'Type de document';

  @override
  String get kidTitle => 'Titre';

  @override
  String get kidUploading => 'Envoi…';

  @override
  String get kidSend => 'Envoyer';

  @override
  String get kidMedicalRecord => 'Dossier médical';

  @override
  String get kidEditProfile => 'Modifier le profil';

  @override
  String get kidTabHistory => 'Antécédents';

  @override
  String get kidTabGrowth => 'Croissance';

  @override
  String get kidTabDocuments => 'Documents';

  @override
  String get cntHowToTitle => 'Mode d’emploi';

  @override
  String get cntHowToSubtitle => 'Comment utiliser l’application';

  @override
  String get cntHowToIntro =>
      'Bienvenue dans votre espace médical familial. Voici un aperçu simple pour profiter de toutes nos fonctionnalités.';

  @override
  String get cntHowToStep1Title => '1. Créer votre compte';

  @override
  String get cntHowToStep1Body =>
      'Inscrivez-vous avec votre adresse e-mail et un mot de passe sécurisé, puis vérifiez votre e-mail en cliquant sur le lien reçu. Connectez-vous ensuite pour accéder à votre espace personnel.';

  @override
  String get cntHowToStep2Title => '2. Ajouter vos enfants';

  @override
  String get cntHowToStep2Body =>
      'Depuis l\'onglet « Enfants », appuyez sur « + » pour créer le profil de votre enfant : nom, prénom, date de naissance et sexe. Vous pourrez ensuite suivre sa santé en détail.';

  @override
  String get cntHowToStep3Title => '3. Suivre la croissance';

  @override
  String get cntHowToStep3Body =>
      'Dans le dossier de votre enfant, ajoutez régulièrement son poids, sa taille et son périmètre crânien. Les courbes de croissance se mettent à jour automatiquement et vous alertent en cas d\'anomalie.';

  @override
  String get cntHowToStep4Title => '4. Gérer les vaccinations';

  @override
  String get cntHowToStep4Body =>
      'Retrouvez le calendrier vaccinal recommandé pour chaque âge, cochez les vaccins effectués et recevez des rappels pour les doses à venir.';

  @override
  String get cntHowToStep5Title => '5. Consulter le dossier médical';

  @override
  String get cntHowToStep5Body =>
      'Accédez aux consultations, ordonnances, documents et notes médicales de votre enfant, centralisés en un seul endroit sécurisé.';

  @override
  String get cntHowToStep6Title => '6. Prendre rendez-vous';

  @override
  String get cntHowToStep6Body =>
      'Depuis l\'onglet « Rendez-vous », choisissez un créneau disponible et réservez une consultation avec votre médecin en quelques clics.';

  @override
  String get cntHowToStep7Title => '7. Regarder vidéos et ressources';

  @override
  String get cntHowToStep7Body =>
      'Parcourez la bibliothèque de vidéos éducatives et de ressources PDF. Utilisez la barre de recherche ou les catégories pour trouver le contenu adapté à votre enfant.';

  @override
  String get cntHowToStep8Title => '8. Appels vidéo & lives';

  @override
  String get cntHowToStep8Body =>
      'Recevez les appels vidéo privés de votre médecin depuis l\'onglet « Appels », et participez aux lives interactifs pour poser vos questions en direct.';

  @override
  String get cntHowToStep9Title => '9. Passer au plan Family';

  @override
  String get cntHowToStep9Body =>
      'Débloquez les vidéos exclusives, les ressources avancées, le chat avec les médecins et les lives en souscrivant à un plan Family ou Family Plus.';

  @override
  String get cntHowToStep10Title => '10. Besoin d\'aide ?';

  @override
  String get cntHowToStep10Body =>
      'Si vous avez une question, contactez notre support à l\'adresse : support@medcin.ma. Nous sommes là pour vous aider.';

  @override
  String get cntHowToFooter => 'Prendre soin de vos enfants, simplement.';

  @override
  String get cntSubscriptionRequired =>
      'Un abonnement actif est requis pour ce contenu.';

  @override
  String get cntPremiumLoadError => 'Impossible de charger le contenu premium.';

  @override
  String get cntPublicLoadError => 'Impossible de charger le contenu public.';

  @override
  String get cntResourceOpenError => 'Impossible d’ouvrir la ressource.';

  @override
  String get cntResourceUnavailable => 'Ressource indisponible.';

  @override
  String get cntVideoUnavailable => 'Vidéo indisponible.';

  @override
  String get cntLockedTitle => 'Contenu verrouillé';

  @override
  String cntLockedBody(String plan) {
    return 'Cette fonctionnalité nécessite l’abonnement $plan.';
  }

  @override
  String get cntLater => 'Plus tard';

  @override
  String get cntSeeOffers => 'Voir les offres';

  @override
  String get cntPremiumHeaderSubtitle =>
      'Vidéos et guides réservés aux abonnés';

  @override
  String get cntPublicHeaderSubtitle => 'Vidéos et ressources gratuites';

  @override
  String get cntSearchVideoAgeHint => 'Rechercher une vidéo, un thème, un âge…';

  @override
  String get cntVideos => 'Vidéos';

  @override
  String get cntResources => 'Ressources';

  @override
  String get cntNoPremiumVideos => 'Aucune vidéo premium disponible';

  @override
  String get cntNoPremiumResources => 'Aucune ressource premium disponible';

  @override
  String get cntNoResources => 'Aucune ressource disponible';

  @override
  String cntNoPremiumMatch(String query) {
    return 'Aucune vidéo premium ne correspond à « $query ». Essayez un autre mot-clé.';
  }

  @override
  String get cntUnlock => 'Débloquer';

  @override
  String get cntWatch => 'Regarder';

  @override
  String get cntResourcesLoadError => 'Impossible de charger les ressources.';

  @override
  String get cntDownloadFailed => 'Échec du téléchargement.';

  @override
  String get cntLinkUnavailable => 'Lien indisponible.';

  @override
  String get cntResourceNotOnDevice =>
      'Ressource introuvable sur cet appareil.';

  @override
  String get cntResourceRemoved => 'Ressource supprimée de cet appareil.';

  @override
  String get cntGuidesHeaderSubtitle => 'Guides et documents de votre médecin';

  @override
  String get cntDelete => 'Supprimer';

  @override
  String get cntOpen => 'Ouvrir';

  @override
  String get cntDownload => 'Télécharger';

  @override
  String get cntPdfDownloadError => 'Impossible de télécharger ce document.';

  @override
  String get cntPdfInvalid => 'Ce fichier n’est pas un PDF valide.';

  @override
  String get cntPdfInvalidHint =>
      'Ouvrez-le avec une application externe ou téléchargez-le.';

  @override
  String get cntPdfOpening => 'Ouverture du PDF…';

  @override
  String get cntPdfOpeningHint => 'Le document s’ouvre dans un nouvel onglet.';

  @override
  String get cntPdfOpened => 'PDF ouvert dans un nouvel onglet.';

  @override
  String get cntPdfOpenedHint =>
      'S’il ne s’affiche pas, rouvrez-le avec le bouton ci-dessous.';

  @override
  String get cntPdfReopen => 'Rouvrir le PDF';

  @override
  String get cntBack => 'Retour';

  @override
  String get cntPlaybackError => 'Erreur de lecture';

  @override
  String cntVideoLoadError(String error) {
    return 'Impossible de charger la vidéo. $error';
  }

  @override
  String get cntNotificationsTitle => 'Notifications';

  @override
  String get cntAllRead => 'Tout est lu';

  @override
  String cntUnreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non lues',
      one: '1 non lue',
    );
    return '$_temp0';
  }

  @override
  String get cntNoNotifications => 'Aucune notification';

  @override
  String get cntNotificationsEmptyBody =>
      'Rappels de rendez-vous, vaccins et documents arriveront ici.';

  @override
  String get cntTermsSubtitle => 'Les règles d\'utilisation de l\'application';

  @override
  String get cntTermsBody =>
      '## 1. Objet\nL\'application accompagne les familles dans le suivi de la santé des enfants : dossier médical numérique, vaccinations, courbes de croissance, rendez-vous, lives, ateliers et contenus éducatifs.\nElle ne remplace ni un diagnostic ni une consultation en présentiel.\n\n## 2. Compte\nLa création d\'un compte est réservée aux personnes majeures, parents ou tuteurs légaux. Vous vous engagez à fournir des informations exactes et à garder votre mot de passe confidentiel.\nUn compte est strictement personnel : ne le partagez pas.\n\n## 3. Formules\nFree : accès aux contenus gratuits.\nFamily : vidéos et guides exclusifs, 2 lives par mois, dossier médical complet.\nFamily Plus : tout Family, 4 lives par mois, chat avec les médecins et coaching individuel.\nLes formules sont souscrites pour la durée choisie : 1, 3 ou 12 mois.\n\n## 4. Consultations et ateliers\nLe pack consultation comprend un échange vidéo de 15 minutes, une ordonnance et un suivi écrit pendant 1 semaine.\nLes ateliers thématiques sont des sessions de groupe d\'environ 60 minutes. Les places sont confirmées après paiement.\n\n## 5. Paiement\nLes tarifs sont affichés en dirhams (MAD), taxes comprises, sur la page de chaque formule, consultation ou atelier avant tout paiement.\nLe règlement se fait par carte bancaire via la plateforme sécurisée CMI. Chaque paiement est unique : aucun prélèvement automatique et aucun renouvellement sans votre accord.\nL\'application ne stocke jamais vos numéros de carte.\n\n## 6. Rétractation et remboursement\nConformément à la loi 31-08 sur la protection du consommateur, vous disposez d\'un délai de 7 jours pour vous rétracter. Ce délai ne s\'applique plus lorsque vous demandez l\'accès immédiat au contenu numérique et que celui-ci a commencé.\nSi un atelier est annulé par nos soins, il est remboursé intégralement.\nToute demande : support@medcin.ma.\n\n## 7. Urgences médicales\nL\'application n\'est pas un service d\'urgence. En cas de danger immédiat pour votre enfant, contactez le SAMU (141) ou rendez-vous aux urgences les plus proches.\n\n## 8. Engagements d\'usage\nVous vous engagez à ne pas publier de contenu injurieux, illégal ou contraire au secret médical, notamment pendant les lives, et à respecter les autres familles et les professionnels de santé.\nTout manquement peut entraîner la suspension du compte.\n\n## 9. Propriété intellectuelle\nLes vidéos, guides, fiches et textes de l\'application sont protégés. Ils sont réservés à un usage personnel et familial : toute reproduction, revente ou diffusion publique est interdite.\n\n## 10. Responsabilité\nLes informations fournies sont éducatives et générales : elles ne constituent pas une prescription. Les décisions médicales concernant votre enfant relèvent du médecin qui le suit.\n\n## 11. Suspension et résiliation\nVous pouvez supprimer votre compte à tout moment depuis votre profil. Nous pouvons suspendre un compte en cas de non-respect des présentes conditions ou d\'impayé.\n\n## 12. Droit applicable et contact\nCes conditions sont soumises au droit marocain. Pour toute question : support@medcin.ma.\n';

  @override
  String get cntPrivacySubtitle => 'Politique de protection de vos données';

  @override
  String get cntPrivacyBody =>
      '## 1. Qui sommes-nous ?\nL\'application est un espace médical familial permettant de suivre la santé de vos enfants : profils enfants, rendez-vous, vaccinations, courbes de croissance, documents médicaux, vidéos éducatives, consultations et abonnements.\n\n## 2. Données collectées\nNous collectons uniquement les données nécessaires au bon fonctionnement du service :\nIdentité : nom, email et mot de passe (chiffré).\nDonnées de santé déclarées : informations santé des enfants (vaccinations, mesures de croissance, documents médicaux) que vous nous transmettez volontairement.\nDonnées d\'utilisation : échanges avec le service client et préférences de navigation.\n\n## 3. Finalités du traitement\nVos données sont utilisées pour :\nCréer et gérer votre compte.\nAssurer le suivi médical de vos enfants (carnet de santé numérique).\nGérer vos abonnements et facturations.\nVous envoyer des notifications liées à votre activité.\nAméliorer nos services et notre expérience utilisateur.\n\n## 4. Base légale\nLe traitement de vos données repose sur :\nVotre consentement lors de la création du compte.\nL\'exécution du contrat de service que vous acceptez en vous inscrivant.\n\n## 5. Conservation des données\nVos données sont conservées aussi longtemps que nécessaire à la fourniture du service. À la suppression de votre compte, vos données sont supprimées ou anonymisées dans un délai maximal de 30 jours, sauf obligation légale contraire.\n\n## 6. Partage des données\nVos données ne sont jamais vendues à des tiers. Elles peuvent être partagées uniquement avec des prestataires techniques (hébergement, paiement, notifications) agissant sous notre contrôle et dans le respect de la confidentialité.\n\n## 7. Sécurité\nNous mettons en œuvre des mesures techniques et organisationnelles pour protéger vos données : chiffrement des mots de passe, connexion sécurisée (HTTPS), contrôle d\'accès strict et audits réguliers.\n\n## 8. Vos droits\nConformément à la loi 09-08 (Maroc) et au RGPD (UE), vous disposez des droits suivants :\nDroit d\'accès, de rectification et d\'effacement.\nDroit à la portabilité de vos données.\nDroit d\'opposition ou de limitation du traitement.\nDroit de retirer votre consentement à tout moment.\n\n## 9. Contact\nPour toute question ou demande relative à vos données personnelles, contactez-nous à : support@medcin.ma.\n\n## 10. Modifications\nLa présente politique peut être mise à jour. Toute modification significative vous sera notifiée via l\'application.\n';

  @override
  String get cntLegalLastUpdatedDefault =>
      'Dernière mise à jour : décembre 2026';

  @override
  String cntLegalUpdatedOn(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String cntSizeMb(String size) {
    return '$size MB';
  }

  @override
  String get bkLoadError => 'Erreur de chargement.';

  @override
  String get bkSlotsLoadError => 'Impossible de charger les créneaux.';

  @override
  String get bkChooseDate => 'Choisir une date';

  @override
  String get bkChooseDateWeekdays => 'Choisir une date (lun-ven)';

  @override
  String get bkModeCabinet => 'Au cabinet';

  @override
  String get bkModeOnline => 'En ligne';

  @override
  String get bkModeOnlineSubtitle => '500 DH · visio';

  @override
  String get bkModeCabinetSubtitle => '400 DH · sur place';

  @override
  String get bkSelectChild => 'Sélectionnez un enfant.';

  @override
  String get bkPickDateAndSlot =>
      'Choisissez une date et un créneau disponible.';

  @override
  String get bkDateMustBeFuture => 'La date doit être dans le futur.';

  @override
  String get bkPaymentLinkUnavailable => 'Lien de paiement indisponible.';

  @override
  String get bkPaymentPageOpenError =>
      'Impossible d’ouvrir la page de paiement.';

  @override
  String get bkAppointmentConfirmedTitle => 'Rendez-vous confirmé';

  @override
  String bkAppointmentPaidMessage(int amount, String mode) {
    return 'Paiement de $amount DH accepté ($mode). Vous recevrez un rappel avant la consultation.';
  }

  @override
  String get bkRequestSubtitle => 'Enfant, date et créneau en quelques gestes';

  @override
  String get bkAddChildFirst =>
      'Ajoutez d\'abord un enfant à votre compte pour prendre rendez-vous.';

  @override
  String get bkFieldChild => 'Enfant';

  @override
  String get bkAppointmentType => 'Type de rendez-vous';

  @override
  String get bkTypeNewborn => 'Accueil du nouveau-né et prise en charge';

  @override
  String get bkTypeBreastfeeding => 'Aide à l\'allaitement maternel';

  @override
  String get bkTypeConstipation => 'Constipation et fuites involontaires';

  @override
  String get bkTypeGrowthDelay => 'Retard de croissance';

  @override
  String get bkTypeEnuresis => 'Énurésie (pipi au lit)';

  @override
  String get bkTypeSpeechDelay => 'Retard de parole';

  @override
  String get bkTypeFoodDiversity => 'Diversification alimentaire';

  @override
  String get bkTypeAutism => 'Trouble du spectre de l\'autisme';

  @override
  String get bkTypeAppetite => 'Perte d\'appétit et alimentation';

  @override
  String get bkTypeMothersGroup => 'Groupes d\'écoute pour mamans épuisées';

  @override
  String get bkAppointmentPlace => 'Lieu du rendez-vous';

  @override
  String get bkAvailableSlots => 'Créneaux disponibles';

  @override
  String get bkNoSlotThatDay => 'Aucun créneau libre ce jour-là.';

  @override
  String get bkReasonHint => 'Motif (ex. fièvre, suivi…)';

  @override
  String get bkMessageForDoctor => 'Message pour le médecin';

  @override
  String bkPayButton(int price, String mode) {
    return 'Payer $price DH · $mode';
  }

  @override
  String get bkCancelRequestTitle => 'Annuler la demande ?';

  @override
  String bkCancelRequestBody(String name, String date) {
    return 'Annuler la demande de rendez-vous pour $name du $date ?';
  }

  @override
  String get bkNo => 'Non';

  @override
  String get bkYes => 'Oui';

  @override
  String get bkYesCancel => 'Oui, annuler';

  @override
  String bkDateAtTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String bkAtTime(String time) {
    return 'à $time';
  }

  @override
  String get bkStatusPending => 'En attente';

  @override
  String get bkStatusConfirmed => 'Confirmé';

  @override
  String get bkStatusDone => 'Terminé';

  @override
  String get bkStatusCancelled => 'Annulé';

  @override
  String bkModePrice(String mode, int price) {
    return '$mode · $price DH';
  }

  @override
  String bkReasonLine(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get bkCancelRequest => 'Annuler la demande';

  @override
  String get bkMyAppointments => 'Mes rendez-vous';

  @override
  String get bkMyAppointmentsSubtitle => 'Consultations à venir et passées';

  @override
  String get bkNoAppointmentsBody =>
      'Aucun rendez-vous pour le moment.\nPrenez rendez-vous avec votre médecin.';

  @override
  String get bkPendingRequests => 'Demandes en attente';

  @override
  String get bkHistory => 'Historique';

  @override
  String get bkTypeVaccine => 'Vaccin';

  @override
  String get bkTypeMeasure => 'Mesure';

  @override
  String get bkTypeCoaching => 'Coaching';

  @override
  String get bkTypeOther => 'Autre';

  @override
  String get bkTypeConsultation => 'Consultation';

  @override
  String get bkRequestSent => 'Demande envoyée.';

  @override
  String get bkAppointmentConfirmed => 'Rendez-vous confirmé.';

  @override
  String get bkScheduleSaved => 'Planning enregistré.';

  @override
  String get bkAppointmentCancelled => 'Rendez-vous annulé.';

  @override
  String get bkWorkshopEnrolledTitle => 'Inscription confirmée';

  @override
  String get bkWorkshopEnrolledMessage =>
      'Bienvenue à l’atelier ! Vous serez prévenu dès que le médecin lancera la session.';

  @override
  String bkPaymentFailed(String error) {
    return 'Paiement impossible : $error';
  }

  @override
  String bkJoinFailedCode(String code, String message) {
    return 'Impossible de rejoindre ($code : $message)';
  }

  @override
  String bkJoinFailedDetail(String error) {
    return 'Impossible de rejoindre ($error)';
  }

  @override
  String get bkJoinFailed => 'Impossible de rejoindre';

  @override
  String get bkNoLivesLeftTitle => 'Plus de lives ce mois-ci';

  @override
  String get bkClose => 'Fermer';

  @override
  String get bkSeeOffers => 'Voir les offres';

  @override
  String get bkCancel => 'Annuler';

  @override
  String bkOpenFailed(String error) {
    return 'Ouverture impossible : $error';
  }

  @override
  String get bkWaitingDoctorNoTime =>
      'En attente du médecin. Vous serez notifié dès qu’il lancera l’atelier.';

  @override
  String bkWaitingDoctorAt(String when) {
    return 'En attente du médecin. Début prévu $when — notification à son arrivée.';
  }

  @override
  String get bkDateTba => 'Date à annoncer';

  @override
  String get bkWorkshopsSubtitle =>
      'Sessions en direct animées par votre médecin';

  @override
  String get bkNoWorkshops => 'Aucun atelier annoncé pour le moment.';

  @override
  String get bkHostedByDefault => 'Animé par Dr Imane El Makhloufi';

  @override
  String bkHostedBy(String name) {
    return 'Animé par $name';
  }

  @override
  String bkHostedByDr(String name) {
    return 'Animé par Dr $name';
  }

  @override
  String get bkWsEnded => 'TERMINÉ';

  @override
  String get bkWsCreditUsed => '1 LIVE UTILISÉ';

  @override
  String get bkWsIncluded => 'INCLUS · 1 LIVE';

  @override
  String get bkWsWaitingDoctor => 'EN ATTENTE DU MÉDECIN';

  @override
  String bkPriceDh(String price) {
    return '$price DH';
  }

  @override
  String bkPriceIncluded(String price) {
    return '$price DH · inclus dans ton abonnement';
  }

  @override
  String get bkDateLabel => 'DATE';

  @override
  String bkMinutes(int count) {
    return '$count min';
  }

  @override
  String bkWorkshopStartsInfo(String when) {
    return 'Le médecin lancera l’atelier $when. Vous recevrez une notification sur votre téléphone dès qu’il sera en direct.';
  }

  @override
  String get bkWorkshopMaterials => 'Supports de l’atelier';

  @override
  String get bkWorkshopEndedButton => 'Atelier terminé';

  @override
  String bkEnrollPrice(String price) {
    return 'S’inscrire · $price DH';
  }

  @override
  String get bkWaitingDoctorButton => 'En attente du médecin';

  @override
  String get bkJoinWorkshop => 'Rejoindre l’atelier';

  @override
  String get bkWorkshopFallbackTitle => 'Atelier';

  @override
  String get bkDocumentFallbackTitle => 'Document';

  @override
  String get bkWorkshopLinkUnavailable => 'Lien de l’atelier indisponible.';

  @override
  String get bkStatusScheduled => 'PROGRAMMÉ';

  @override
  String get bkStatusEnded => 'TERMINÉ';

  @override
  String get bkStatusCanceled => 'ANNULÉ';

  @override
  String get bkStatusRinging => 'APPEL ENTRANT';

  @override
  String get bkLiveJustStarted => 'Un live vient de commencer !';

  @override
  String get bkVoteSaved => 'Vote enregistré. Merci !';

  @override
  String bkLiveTitle(String title) {
    return 'Live — $title';
  }

  @override
  String get bkSubscriptionRequired => 'Abonnement requis';

  @override
  String bkLiveReservedFor(String plan) {
    return 'Ce live est réservé aux abonnés $plan. Souscrivez pour y accéder.';
  }

  @override
  String get bkLivesTitle => 'Lives du Docteur';

  @override
  String get bkNoLiveAvailable => 'Aucun live disponible';

  @override
  String get bkUpcoming => 'À venir';

  @override
  String get bkLivePolls => 'Sondages du live';

  @override
  String get bkPollClosed => 'Fermé';

  @override
  String get bkTapToVote => 'Touchez une option pour voter.';

  @override
  String get bkNoVotesYet => 'Aucun vote pour le moment.';

  @override
  String bkVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String bkDoctorName(String name) {
    return 'Dr. $name';
  }

  @override
  String get bkJoinLive => 'Rejoindre le live';

  @override
  String get bkEnrollLive => 'S\'inscrire au live';

  @override
  String get bkCallEnded => 'Cet appel est terminé.';

  @override
  String get bkCallJoinFailed => 'Impossible de rejoindre l\'appel';

  @override
  String bkCallWithDoctor(String name) {
    return 'Appel — Dr. $name';
  }

  @override
  String get bkDoctorFallback => 'Médecin';

  @override
  String get bkCallsTitle => 'Appels du Médecin';

  @override
  String get bkNoCalls => 'Aucun appel du médecin';

  @override
  String get bkRefresh => 'Actualiser';

  @override
  String get bkCallActive => 'EN COURS';

  @override
  String get bkPrivateVideoCall => 'Appel vidéo privé';

  @override
  String get bkJoinCall => 'Rejoindre l\'appel';

  @override
  String get bkIncomingCall => 'Appel entrant';

  @override
  String get bkVideoCall => 'Appel vidéo';

  @override
  String get bkDecline => 'Refuser';

  @override
  String get bkAccept => 'Accepter';

  @override
  String get bkPaymentUrlMissing => 'URL de paiement manquante';

  @override
  String get bkPaymentStarted => 'Paiement lancé — vérification automatique.';

  @override
  String get bkSubscriptionActivatedTitle => 'Abonnement activé';

  @override
  String get bkSubscriptionActivatedMessage =>
      'Paiement accepté. Les lives et le contenu Premium sont débloqués pour votre famille.';

  @override
  String get bkCancelSubscriptionTitle => 'Résilier ?';

  @override
  String get bkCancelSubscriptionBody =>
      'Votre abonnement restera actif jusqu\'à la fin de la période.';

  @override
  String get bkFreePlan => 'Plan Gratuit';

  @override
  String get bkPlansSection => 'Plans';

  @override
  String get bkInvoicesSection => 'Factures';

  @override
  String get bkUpgradeToFamily =>
      'Passez à Family pour débloquer tous les avantages.';

  @override
  String bkExpiresOn(String date) {
    return 'Expire le $date';
  }

  @override
  String get bkActive => 'Actif';

  @override
  String get bkCancelSubscription => 'Résilier';

  @override
  String bkLivesPerMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lives par mois',
      one: '1 live par mois',
    );
    return '$_temp0';
  }

  @override
  String bkPriceMad(String price) {
    return '$price MAD';
  }

  @override
  String bkTierMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String bkTierYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get bkSubscriptionActive => 'Abonnement actif';

  @override
  String get bkSubscribe => 'S\'abonner';

  @override
  String bkInvoiceNumber(String id) {
    return 'Facture #$id';
  }

  @override
  String get bkContinue => 'Continuer';

  @override
  String get bkSecurePayment => 'Paiement sécurisé';

  @override
  String bkLivesRemaining(String plan) {
    return 'Lives restants · $plan';
  }

  @override
  String get bkCounterExhausted => 'Compteur épuisé ce mois-ci';

  @override
  String bkCreditsAvailable(int remaining, int quota) {
    return '$remaining sur $quota disponibles';
  }

  @override
  String get bkCreditsExhaustedHint =>
      'Inscris-toi individuellement aux ateliers ou attends la réinitialisation.';

  @override
  String get bkCreditsRuleHint =>
      '1 live ou atelier = 1 crédit. Revenir sur le même live est gratuit.';

  @override
  String get bkPlanFree => 'Gratuit';

  @override
  String get bkChatClosedByDoctor =>
      'Cette conversation est fermée par le médecin. Vous ne pouvez plus envoyer de message.';

  @override
  String get bkChatWasClosed =>
      'Cette conversation a été fermée par le médecin. Vous ne pouvez plus envoyer de message.';

  @override
  String get bkSendFailed => 'Échec de l\'envoi. Veuillez réessayer.';

  @override
  String get bkConversationClosed => 'Conversation fermée';

  @override
  String get bkYourDoctor => 'Votre médecin';

  @override
  String get bkConnected => 'Connecté';

  @override
  String get bkOffline => 'Hors ligne';

  @override
  String get bkStartConversation => 'Commencez la conversation.';

  @override
  String get bkChatClosedBanner =>
      'Conversation fermée par le médecin. Vous ne pouvez plus envoyer de message.';

  @override
  String get bkMessageHint => 'Écrivez votre message…';

  @override
  String get bkMessagingTitle => 'Messagerie';

  @override
  String bkRealtimeUnavailable(String error) {
    return 'Temps réel indisponible — $error. Appuyez pour réessayer.';
  }

  @override
  String get bkNoConversations => 'Aucune conversation';

  @override
  String get bkNoConversationsBody =>
      'Votre médecin ouvre la conversation quand un suivi le demande. Son premier message apparaîtra ici et vous serez prévenu.';

  @override
  String get bkConversationClosedShort => 'Fermée';

  @override
  String get drCallCreateFailed => 'Impossible de créer l\'appel';

  @override
  String drCallTitle(String name) {
    return 'Appel — $name';
  }

  @override
  String get drVideoCallsTitle => 'Appels vidéo';

  @override
  String get drNoParentContacts => 'Aucun parent dans vos contacts';

  @override
  String get drRefresh => 'Actualiser';

  @override
  String get drCallAction => 'Appeler';

  @override
  String get drDoctorSpace => 'Espace Médecin';

  @override
  String get drConnected => 'Connecté';

  @override
  String get drHelloComma => 'Bonjour,';

  @override
  String get drLiveCardTitle => 'Live';

  @override
  String get drLiveCardSubtitle =>
      'Lancer ou rejoindre un direct\nen vidéo avec vos patients.';

  @override
  String get drCallCardTitle => 'Appel';

  @override
  String get drCallCardSubtitle =>
      'Vidéo-appel en direct avec\nun parent en 1 clic.';

  @override
  String get drMessagesCardSubtitle =>
      'Discutez en temps réel avec\nvos patients.';

  @override
  String get drAppointmentsCardSubtitle =>
      'Gérez les demandes de\nrendez-vous des parents.';

  @override
  String get drPlanningCardTitle => 'Planning';

  @override
  String get drPlanningCardSubtitle =>
      'Définissez vos jours et\nhoraires de consultation.';

  @override
  String get drLoadError => 'Erreur de chargement.';

  @override
  String drDateAtTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get drConfirmAppointmentTitle => 'Confirmer le rendez-vous';

  @override
  String drAdjustDateFor(String name) {
    return 'Ajustez la date/heure si nécessaire pour $name.';
  }

  @override
  String get drConfirm => 'Confirmer';

  @override
  String get drRefuseRequestTitle => 'Refuser la demande ?';

  @override
  String get drReasonOptional => 'Motif (optionnel)';

  @override
  String get drBack => 'Retour';

  @override
  String get drRefuse => 'Refuser';

  @override
  String get drPlaceCabinet => 'AU CABINET · 400 DH';

  @override
  String get drPlaceOnline => 'EN LIGNE · 500 DH';

  @override
  String get drPlaceCabinetHint => 'Le parent vient au cabinet';

  @override
  String get drPlaceOnlineHint => 'Consultation vidéo à distance';

  @override
  String get drOnSite => 'SUR PLACE';

  @override
  String get drPending => 'En attente';

  @override
  String drParentLabel(String name) {
    return 'Parent : $name';
  }

  @override
  String drReasonLabel(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get drPendingRequests => 'Demandes en attente';

  @override
  String get drUpcoming => 'À venir';

  @override
  String get drNoAppointmentRequests =>
      'Aucune demande de rendez-vous\npour le moment.';

  @override
  String get drDayMonday => 'Lundi';

  @override
  String get drDayTuesday => 'Mardi';

  @override
  String get drDayWednesday => 'Mercredi';

  @override
  String get drDayThursday => 'Jeudi';

  @override
  String get drDayFriday => 'Vendredi';

  @override
  String get drDaySaturday => 'Samedi';

  @override
  String get drDaySunday => 'Dimanche';

  @override
  String drHoursTitle(String day) {
    return '$day — Horaires';
  }

  @override
  String get drLeaveDayEmpty => 'Laissez le jour vide pour fermer.';

  @override
  String drStartAt(String time) {
    return 'Début $time';
  }

  @override
  String drEndAt(String time) {
    return 'Fin $time';
  }

  @override
  String get drCloseDay => 'Fermer le jour';

  @override
  String get drSave => 'Enregistrer';

  @override
  String get drSaveError => 'Erreur d\'enregistrement.';

  @override
  String get drMySchedule => 'Mon planning';

  @override
  String get drSaving => 'Enregistrement…';

  @override
  String get drSaveSchedule => 'Enregistrer le planning';

  @override
  String get drClosed => 'Fermé';

  @override
  String get drCloseThisDay => 'Fermer ce jour';

  @override
  String get drEdit => 'Modifier';

  @override
  String get drNewLive => 'Nouveau live';

  @override
  String get drLiveTitleField => 'Titre du live';

  @override
  String get drTitleRequired => 'Titre requis';

  @override
  String get drThemeField => 'Thème (ex: Vaccins)';

  @override
  String get drThemeRequired => 'Thème requis';

  @override
  String get drStartField => 'Début (AAAA-MM-JJ HH:MM:SS)';

  @override
  String get drDateRequired => 'Date requise';

  @override
  String get drDateAfterNow => 'Date après maintenant';

  @override
  String get drLiveAudience => 'Public du live';

  @override
  String get drAllSubscribers => 'Tous les abonnés';

  @override
  String get drFamilyOnly => 'Family uniquement';

  @override
  String get drFamilyPlusOnly => 'Family Plus uniquement';

  @override
  String get drCancel => 'Annuler';

  @override
  String get drCreate => 'Créer';

  @override
  String get drLiveCreateFailed => 'Création du live impossible';

  @override
  String drLiveRoomTitle(String title) {
    return 'Live — $title';
  }

  @override
  String get drEndLiveTitle => 'Terminer le live ?';

  @override
  String get drYesEnd => 'Oui, terminer';

  @override
  String get drMyLives => 'Mes Lives';

  @override
  String get drStartLive => 'Lancer un live';

  @override
  String get drNoLives => 'Aucun live pour le moment';

  @override
  String get drStatusLive => 'EN DIRECT';

  @override
  String get drStatusScheduled => 'PROGRAMMÉ';

  @override
  String get drStatusEnded => 'TERMINÉ';

  @override
  String get drStatusCanceled => 'ANNULÉ';

  @override
  String get drLaunch => 'Lancer';

  @override
  String get drJoin => 'Rejoindre';

  @override
  String get drEndCallTitle => 'Terminer l\'appel ?';

  @override
  String get drEndCallBody =>
      'L\'appel sera terminé pour tous les participants.';

  @override
  String get drEnd => 'Terminer';

  @override
  String drNewPollFromDoctor(String question) {
    return 'Nouveau sondage du docteur : « $question »';
  }

  @override
  String get drVoteSaved => 'Vote enregistré. Merci !';

  @override
  String get drNewPoll => 'Nouveau sondage';

  @override
  String get drPollQuestion => 'Question du sondage';

  @override
  String drPollOption(int number) {
    return 'Option $number';
  }

  @override
  String get drAddOption => 'Ajouter une option';

  @override
  String get drLaunchPoll => 'Lancer le sondage';

  @override
  String get drLivePolls => 'Sondages du live';

  @override
  String get drNewShort => 'Nouveau';

  @override
  String get drCollapsePolls => 'Réduire les sondages';

  @override
  String get drNoPolls => 'Aucun sondage pour le moment.';

  @override
  String get drStartPoll => 'Lancer un sondage';

  @override
  String get drClose => 'Fermer';

  @override
  String get drDelete => 'Supprimer';

  @override
  String get drTapToVote => 'Touchez une option pour voter.';

  @override
  String get drNoVotes => 'Aucun vote pour le moment.';

  @override
  String drVotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$_temp0';
  }

  @override
  String get drShareMyScreen => 'Partager mon écran';

  @override
  String get drEndCall => 'Terminer l\'appel';

  @override
  String get drLeave => 'Quitter';

  @override
  String get drRoomOpenFailed => 'Impossible d\'ouvrir la salle';

  @override
  String get drShareScreenTitle => 'Partager ton écran';

  @override
  String get drShareScreenBody =>
      'Pendant un live, seul le docteur peut partager son écran.\n\nLe partage n\'est pas possible depuis l\'application du téléphone : les navigateurs intégrés aux mobiles ne savent pas capturer l\'écran. Ouvre le live sur ton ordinateur, le bouton « Share screen » apparaît dans la salle et les parents voient ton écran dans l\'app.';

  @override
  String get drAddressCopied => 'Adresse copiée — ouvre-la sur ton ordinateur.';

  @override
  String get drCopy => 'Copier';

  @override
  String get drParentsCantSeeButton =>
      'Les parents ne voient pas ce bouton : ils ne peuvent que regarder.';

  @override
  String get drUnderstood => 'Compris';

  @override
  String get drMyProfile => 'Mon profil';

  @override
  String get drDownloadFailed => 'Téléchargement impossible';

  @override
  String get drServerTooSlow => 'Le serveur met trop de temps à répondre.';

  @override
  String drUnexpectedError(String error) {
    return 'Erreur inattendue ($error)';
  }

  @override
  String get drGenericError => 'Une erreur est survenue';

  @override
  String get drServerUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get drEmailRequired => 'Email requis';

  @override
  String get drEmailInvalid => 'Email invalide';

  @override
  String get drPasswordRequired => 'Mot de passe requis';

  @override
  String drMinChars(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other: 'Minimum $min caractères',
    );
    return '$_temp0';
  }

  @override
  String get drThisFieldRequired => 'Ce champ requis';

  @override
  String drFieldRequired(String label) {
    return '$label requis';
  }

  @override
  String get drInvalidValue => 'Valeur invalide';

  @override
  String get drMustBePositive => 'Doit être positif';

  @override
  String get drCamMicRequired => 'Caméra et micro requis';

  @override
  String get drCamMicBody =>
      'Pour passer ou recevoir un appel vidéo, autorisez la caméra et le microphone dans les réglages de votre téléphone.';

  @override
  String get drLater => 'Plus tard';

  @override
  String get drOpenSettings => 'Ouvrir les réglages';

  @override
  String get drEmptyFile => 'Fichier vide reçu.';

  @override
  String get drCannotOpenFile => 'Impossible d’ouvrir le fichier.';

  @override
  String get drNoAppToOpen =>
      'Aucune application disponible pour ouvrir ce fichier.';

  @override
  String get acceptLegalPrefix => 'J\'accepte les ';

  @override
  String get acceptLegalAnd => ' et la ';

  @override
  String get termsOfUseLink => 'Conditions générales d\'utilisation';

  @override
  String get permTitle => 'Autorisations';

  @override
  String get permNotifications => 'Notifications';

  @override
  String get permNotificationsHint =>
      'Rappels de rendez-vous, vaccins et messages';

  @override
  String get permCamera => 'Caméra';

  @override
  String get permCameraHint => 'Pour les appels vidéo et les lives';

  @override
  String get permMicrophone => 'Micro';

  @override
  String get permMicrophoneHint =>
      'Pour qu\'on vous entende pendant les appels et les lives';

  @override
  String get permSettingsNote =>
      'Pour retirer une autorisation, les réglages de votre téléphone s\'ouvrent.';
}
