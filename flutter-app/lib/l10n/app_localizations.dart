import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr')
  ];

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navChild.
  ///
  /// In fr, this message translates to:
  /// **'Enfant'**
  String get navChild;

  /// No description provided for @navSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement'**
  String get navSubscription;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Langue de l\'application'**
  String get languageSubtitle;

  /// No description provided for @fieldEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPassword;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'L\'email est requis.'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe est requis.'**
  String get passwordRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide.'**
  String get invalidEmail;

  /// No description provided for @passwordMin8.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum.'**
  String get passwordMin8;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get passwordsDontMatch;

  /// No description provided for @sending.
  ///
  /// In fr, this message translates to:
  /// **'Envoi...'**
  String get sending;

  /// No description provided for @serverConnectionError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de connexion au serveur.'**
  String get serverConnectionError;

  /// No description provided for @networkErrorRetry.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de réseau. Réessayez.'**
  String get networkErrorRetry;

  /// No description provided for @resendLink.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le lien'**
  String get resendLink;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @termsLink.
  ///
  /// In fr, this message translates to:
  /// **'Conditions générales'**
  String get termsLink;

  /// No description provided for @privacyLink.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get privacyLink;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @loginHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Veillons ensemble sur vos enfants'**
  String get loginHeadline;

  /// No description provided for @loginTagline.
  ///
  /// In fr, this message translates to:
  /// **'Parce que leur sourire est notre plus beau remède.'**
  String get loginTagline;

  /// No description provided for @dataEncrypted.
  ///
  /// In fr, this message translates to:
  /// **'Données chiffrées'**
  String get dataEncrypted;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPasswordLink;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte ? '**
  String get noAccount;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @checkYourEmail.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre email'**
  String get checkYourEmail;

  /// No description provided for @invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants invalides'**
  String get invalidCredentials;

  /// No description provided for @verificationResent.
  ///
  /// In fr, this message translates to:
  /// **'Email de vérification renvoyé. Vérifiez votre boîte mail.'**
  String get verificationResent;

  /// No description provided for @resendVerificationLink.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le lien de vérification'**
  String get resendVerificationLink;

  /// No description provided for @legalAcceptNote.
  ///
  /// In fr, this message translates to:
  /// **'En vous connectant, vous acceptez nos conditions :'**
  String get legalAcceptNote;

  /// No description provided for @doctorSignature.
  ///
  /// In fr, this message translates to:
  /// **'Dr Imane El Makhloufi · Pédiatre'**
  String get doctorSignature;

  /// No description provided for @doctorWelcomeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Je suis heureuse de veiller sur vos enfants avec vous.'**
  String get doctorWelcomeMessage;

  /// No description provided for @nameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est requis.'**
  String get nameRequired;

  /// No description provided for @fullNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Indique ton prénom et ton nom complets.'**
  String get fullNameRequired;

  /// No description provided for @confirmPasswordPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez le mot de passe.'**
  String get confirmPasswordPrompt;

  /// No description provided for @mustAcceptTerms.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez accepter les conditions générales et la politique de confidentialité.'**
  String get mustAcceptTerms;

  /// No description provided for @registerSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Inscription réussie ! Vérifiez votre email.'**
  String get registerSuccess;

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour suivre la santé de vos enfants'**
  String get registerSubtitle;

  /// No description provided for @fieldFullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fieldFullName;

  /// No description provided for @fieldPasswordMin.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe (8+)'**
  String get fieldPasswordMin;

  /// No description provided for @fieldConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation'**
  String get fieldConfirmation;

  /// No description provided for @registerButton.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get registerButton;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? '**
  String get alreadyAccount;

  /// No description provided for @forgotCodeSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe, un code vous a été envoyé par email.'**
  String get forgotCodeSent;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre email pour recevoir un lien de réinitialisation.'**
  String get forgotSubtitle;

  /// No description provided for @sendLink.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get sendLink;

  /// No description provided for @resetDone.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe réinitialisé. Connectez-vous.'**
  String get resetDone;

  /// No description provided for @resetInvalidCode.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide ou expiré. Veuillez réessayer.'**
  String get resetInvalidCode;

  /// No description provided for @resetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get resetTitle;

  /// No description provided for @resetSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code reçu par email et définissez votre nouveau mot de passe.'**
  String get resetSubtitle;

  /// No description provided for @code4Required.
  ///
  /// In fr, this message translates to:
  /// **'Code à 4 chiffres requis'**
  String get code4Required;

  /// No description provided for @fieldNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get fieldNewPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get fieldConfirmPassword;

  /// No description provided for @resetButton.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetButton;

  /// No description provided for @verifyLinkSent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau lien envoyé. Vérifiez votre boîte mail.'**
  String get verifyLinkSent;

  /// No description provided for @emailVerifiedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Email vérifié avec succès ! Vous pouvez maintenant vous connecter.'**
  String get emailVerifiedSuccess;

  /// No description provided for @emailNotVerifiedYet.
  ///
  /// In fr, this message translates to:
  /// **'Email non vérifié pour le moment. Ouvrez le lien reçu par email.'**
  String get emailNotVerifiedYet;

  /// No description provided for @verifyStatusError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier le statut. Réessayez.'**
  String get verifyStatusError;

  /// No description provided for @verifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérification email'**
  String get verifyTitle;

  /// No description provided for @verifyHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre adresse'**
  String get verifyHeadline;

  /// No description provided for @verifyLead.
  ///
  /// In fr, this message translates to:
  /// **'Un lien de vérification vous a été envoyé par email.'**
  String get verifyLead;

  /// No description provided for @verifyStepOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez votre boîte mail'**
  String get verifyStepOpen;

  /// No description provided for @verifyStepClick.
  ///
  /// In fr, this message translates to:
  /// **'Cliquez sur le lien dans l’email envoyé à :'**
  String get verifyStepClick;

  /// No description provided for @verifyHelp.
  ///
  /// In fr, this message translates to:
  /// **'Après avoir cliqué sur le lien, revenez ici et appuyez sur « J’ai vérifié mon email ». Pensez à vérifier vos spams.'**
  String get verifyHelp;

  /// No description provided for @verifyDoneButton.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai vérifié mon email'**
  String get verifyDoneButton;

  /// No description provided for @backToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get backToLogin;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte Dr. imane'**
  String get profileSubtitle;

  /// No description provided for @roleDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Médecin'**
  String get roleDoctor;

  /// No description provided for @messagesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @unreadCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 non lu} other{{count} non lus}}'**
  String unreadCount(int count);

  /// No description provided for @messagesSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos échanges avec le cabinet'**
  String get messagesSubtitle;

  /// No description provided for @mySubscription.
  ///
  /// In fr, this message translates to:
  /// **'Mon abonnement'**
  String get mySubscription;

  /// No description provided for @mySubscriptionSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Formules, factures et résiliation'**
  String get mySubscriptionSubtitle;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @logoutSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de cet appareil'**
  String get logoutSubtitle;

  /// No description provided for @verificationEmailResent.
  ///
  /// In fr, this message translates to:
  /// **'Email de vérification renvoyé.'**
  String get verificationEmailResent;

  /// No description provided for @emailNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Email non vérifié'**
  String get emailNotVerified;

  /// No description provided for @emailNotVerifiedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre adresse email pour profiter de tous les services.'**
  String get emailNotVerifiedBody;

  /// No description provided for @verifyNow.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier maintenant'**
  String get verifyNow;

  /// No description provided for @supportQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Un problème ou une question ?'**
  String get supportQuestion;

  /// No description provided for @supportWriteUs.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez-nous à {email}'**
  String supportWriteUs(String email);

  /// No description provided for @greetingDay.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get greetingDay;

  /// No description provided for @greetingEvening.
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In fr, this message translates to:
  /// **'{hello}, {name}'**
  String greetingWithName(String hello, String name);

  /// No description provided for @homeTaglineNoChildren.
  ///
  /// In fr, this message translates to:
  /// **'Des conseils fiables, à portée de main.'**
  String get homeTaglineNoChildren;

  /// No description provided for @howIsChild.
  ///
  /// In fr, this message translates to:
  /// **'Comment va {name} aujourd\'hui ?'**
  String howIsChild(String name);

  /// No description provided for @howAreChildren.
  ///
  /// In fr, this message translates to:
  /// **'Comment vont {names} aujourd\'hui ?'**
  String howAreChildren(String names);

  /// No description provided for @namesJoin.
  ///
  /// In fr, this message translates to:
  /// **'{first} et {last}'**
  String namesJoin(String first, String last);

  /// No description provided for @listSeparator.
  ///
  /// In fr, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @tourRdvTitle.
  ///
  /// In fr, this message translates to:
  /// **'Prendre rendez-vous'**
  String get tourRdvTitle;

  /// No description provided for @tourRdvBody.
  ///
  /// In fr, this message translates to:
  /// **'Touchez ce bouton pour choisir un créneau libre et réserver en quelques secondes.'**
  String get tourRdvBody;

  /// No description provided for @tourLivesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lives et appels'**
  String get tourLivesTitle;

  /// No description provided for @tourLivesBody.
  ///
  /// In fr, this message translates to:
  /// **'Le point lumineux signale un live en cours. Juste à côté, vos appels vidéo avec le médecin.'**
  String get tourLivesBody;

  /// No description provided for @familyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre famille'**
  String get familyTitle;

  /// No description provided for @tourFamilyBody.
  ///
  /// In fr, this message translates to:
  /// **'Prochain rendez-vous, vaccins à prévoir et dernière mesure : l\'essentiel de vos enfants en un coup d\'œil. Touchez une ligne pour y aller.'**
  String get tourFamilyBody;

  /// No description provided for @workshopsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ateliers thématiques'**
  String get workshopsTitle;

  /// No description provided for @tourWorkshopsBody.
  ///
  /// In fr, this message translates to:
  /// **'Des sessions en direct que votre médecin ajoute au fil de l\'année. Chaque atelier se réserve séparément, à la date annoncée.'**
  String get tourWorkshopsBody;

  /// No description provided for @premiumTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenu Premium'**
  String get premiumTitle;

  /// No description provided for @tourPremiumBody.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos exclusives et guides réservés aux familles abonnées, préparés par votre médecin.'**
  String get tourPremiumBody;

  /// No description provided for @publicTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenu public'**
  String get publicTitle;

  /// No description provided for @tourPublicBody.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos et ressources gratuites pour toute la famille, sans abonnement.'**
  String get tourPublicBody;

  /// No description provided for @recentVideos.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos récentes'**
  String get recentVideos;

  /// No description provided for @tourVideosBody.
  ///
  /// In fr, this message translates to:
  /// **'Filtrez par thème : les vidéos se mettent à jour instantanément.'**
  String get tourVideosBody;

  /// No description provided for @tourRecordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le carnet de vos enfants'**
  String get tourRecordTitle;

  /// No description provided for @tourRecordBody.
  ///
  /// In fr, this message translates to:
  /// **'Croissance, vaccins, antécédents et documents — un carnet par enfant, toujours à jour.'**
  String get tourRecordBody;

  /// No description provided for @tourPlanTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre formule'**
  String get tourPlanTitle;

  /// No description provided for @tourPlanBody.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit, Family ou Family Plus : débloquez les lives et le contenu quand vous en avez besoin.'**
  String get tourPlanBody;

  /// No description provided for @tourNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos notifications'**
  String get tourNotifTitle;

  /// No description provided for @tourNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de rendez-vous, vaccins à prévoir et nouveaux documents arrivent ici.'**
  String get tourNotifBody;

  /// No description provided for @premiumSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos exclusives et ressources pour votre famille'**
  String get premiumSubtitle;

  /// No description provided for @publicSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos et ressources gratuites pour votre famille'**
  String get publicSubtitle;

  /// No description provided for @resetAction.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetAction;

  /// No description provided for @searchVideoHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une vidéo, un thème…'**
  String get searchVideoHint;

  /// No description provided for @homeBrandTagline.
  ///
  /// In fr, this message translates to:
  /// **'Espace médical familial'**
  String get homeBrandTagline;

  /// No description provided for @quickLives.
  ///
  /// In fr, this message translates to:
  /// **'Lives'**
  String get quickLives;

  /// No description provided for @quickAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get quickAppointments;

  /// No description provided for @quickCalls.
  ///
  /// In fr, this message translates to:
  /// **'Appels'**
  String get quickCalls;

  /// No description provided for @liveNow.
  ///
  /// In fr, this message translates to:
  /// **'En direct'**
  String get liveNow;

  /// No description provided for @upcomingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{{count} à venir}}'**
  String upcomingCount(int count);

  /// No description provided for @workshopsDefaultSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Sessions en direct ajoutées par votre médecin'**
  String get workshopsDefaultSubtitle;

  /// No description provided for @workshopLiveJoin.
  ///
  /// In fr, this message translates to:
  /// **'{title} · en cours, rejoignez-le'**
  String workshopLiveJoin(String title);

  /// No description provided for @allCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get allCategories;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @videosLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les vidéos.'**
  String get videosLoadError;

  /// No description provided for @noVideosTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo disponible'**
  String get noVideosTitle;

  /// No description provided for @noVideosBody.
  ///
  /// In fr, this message translates to:
  /// **'Les vidéos publiées apparaîtront ici.'**
  String get noVideosBody;

  /// No description provided for @noVideoFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo trouvée'**
  String get noVideoFound;

  /// No description provided for @noMatchQuery.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo ne correspond à « {query} ». Essayez un autre mot-clé.'**
  String noMatchQuery(String query);

  /// No description provided for @noMatchQueryInTheme.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo ne correspond à « {query} » dans le thème {theme}. Essayez un autre mot-clé.'**
  String noMatchQueryInTheme(String query, String theme);

  /// No description provided for @noVideoInTheme.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo dans le thème {theme} pour le moment.'**
  String noVideoInTheme(String theme);

  /// No description provided for @clearFilters.
  ///
  /// In fr, this message translates to:
  /// **'Effacer les filtres'**
  String get clearFilters;

  /// No description provided for @nextAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Prochain rendez-vous'**
  String get nextAppointment;

  /// No description provided for @noAppointment.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez‑vous'**
  String get noAppointment;

  /// No description provided for @vaccinesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vaccins'**
  String get vaccinesLabel;

  /// No description provided for @recordToComplete.
  ///
  /// In fr, this message translates to:
  /// **'Carnet à compléter'**
  String get recordToComplete;

  /// No description provided for @vaccinesUpToDate.
  ///
  /// In fr, this message translates to:
  /// **'À jour, rien à prévoir'**
  String get vaccinesUpToDate;

  /// No description provided for @vaccinesDueCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{{count} à prévoir}}'**
  String vaccinesDueCount(int count);

  /// No description provided for @seeRecord.
  ///
  /// In fr, this message translates to:
  /// **'Voir le carnet'**
  String get seeRecord;

  /// No description provided for @lastMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mesure'**
  String get lastMeasure;

  /// No description provided for @noMeasureYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mesure encore'**
  String get noMeasureYet;

  /// No description provided for @addFirstMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la première'**
  String get addFirstMeasure;

  /// No description provided for @unitKg.
  ///
  /// In fr, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitCm.
  ///
  /// In fr, this message translates to:
  /// **'cm'**
  String get unitCm;

  /// No description provided for @clearSearch.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get clearSearch;

  /// No description provided for @searchResults.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune vidéo trouvée pour « {query} »} =1{1 vidéo trouvée pour « {query} »} other{{count} vidéos trouvées pour « {query} »}}'**
  String searchResults(int count, String query);

  /// No description provided for @clearAction.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clearAction;

  /// No description provided for @tourStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String tourStepOf(int current, int total);

  /// No description provided for @tourSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get tourSkip;

  /// No description provided for @tourFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get tourFinish;

  /// No description provided for @tourNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get tourNext;

  /// No description provided for @quotedMessage.
  ///
  /// In fr, this message translates to:
  /// **'« {text} »'**
  String quotedMessage(String text);

  /// No description provided for @medDossierLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le dossier médical.'**
  String get medDossierLoadError;

  /// No description provided for @medGenericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue : {error}'**
  String medGenericError(String error);

  /// No description provided for @medWeightHigh.
  ///
  /// In fr, this message translates to:
  /// **'Poids élevé'**
  String get medWeightHigh;

  /// No description provided for @medWeightLow.
  ///
  /// In fr, this message translates to:
  /// **'Poids bas'**
  String get medWeightLow;

  /// No description provided for @medAllergySevere.
  ///
  /// In fr, this message translates to:
  /// **'Allergie sévère'**
  String get medAllergySevere;

  /// No description provided for @medAllergyDeclared.
  ///
  /// In fr, this message translates to:
  /// **'Allergie déclarée'**
  String get medAllergyDeclared;

  /// No description provided for @medDossierTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dossier médical · {name}'**
  String medDossierTitle(String name);

  /// No description provided for @medRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get medRefresh;

  /// No description provided for @medDossierUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Dossier indisponible.'**
  String get medDossierUnavailable;

  /// No description provided for @medAllergies.
  ///
  /// In fr, this message translates to:
  /// **'Allergies'**
  String get medAllergies;

  /// No description provided for @medAddAllergy.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une allergie'**
  String get medAddAllergy;

  /// No description provided for @medAllergy.
  ///
  /// In fr, this message translates to:
  /// **'Allergie'**
  String get medAllergy;

  /// No description provided for @medSeverityLine.
  ///
  /// In fr, this message translates to:
  /// **'Sévérité : {severity}'**
  String medSeverityLine(String severity);

  /// No description provided for @medAllergyDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Allergie supprimée.'**
  String get medAllergyDeleted;

  /// No description provided for @medNoAllergy.
  ///
  /// In fr, this message translates to:
  /// **'Aucune allergie déclarée.'**
  String get medNoAllergy;

  /// No description provided for @medObservations.
  ///
  /// In fr, this message translates to:
  /// **'Observations'**
  String get medObservations;

  /// No description provided for @medAddObservation.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une observation'**
  String get medAddObservation;

  /// No description provided for @medObservationDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Observation supprimée.'**
  String get medObservationDeleted;

  /// No description provided for @medNoObservation.
  ///
  /// In fr, this message translates to:
  /// **'Aucune observation. Notez ici ce que vous observez à la maison.'**
  String get medNoObservation;

  /// No description provided for @medAntecedents.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents'**
  String get medAntecedents;

  /// No description provided for @medAddAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un antécédent'**
  String get medAddAntecedent;

  /// No description provided for @medAntecedentDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Antécédent supprimé.'**
  String get medAntecedentDeleted;

  /// No description provided for @medNoAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun antécédent déclaré.'**
  String get medNoAntecedent;

  /// No description provided for @medMeasures.
  ///
  /// In fr, this message translates to:
  /// **'Mesures'**
  String get medMeasures;

  /// No description provided for @medAddMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une mesure'**
  String get medAddMeasure;

  /// No description provided for @medMeasureWeight.
  ///
  /// In fr, this message translates to:
  /// **'{value} kg'**
  String medMeasureWeight(String value);

  /// No description provided for @medMeasureHeight.
  ///
  /// In fr, this message translates to:
  /// **'{value} cm'**
  String medMeasureHeight(String value);

  /// No description provided for @medMeasureHead.
  ///
  /// In fr, this message translates to:
  /// **'PC {value} cm'**
  String medMeasureHead(String value);

  /// No description provided for @medMeasureTemp.
  ///
  /// In fr, this message translates to:
  /// **'{value}°C'**
  String medMeasureTemp(String value);

  /// No description provided for @medTemperatureLine.
  ///
  /// In fr, this message translates to:
  /// **'Température {value}°C'**
  String medTemperatureLine(String value);

  /// No description provided for @medMeasureSpo2.
  ///
  /// In fr, this message translates to:
  /// **'SpO₂ {value}%'**
  String medMeasureSpo2(String value);

  /// No description provided for @medMeasureBp.
  ///
  /// In fr, this message translates to:
  /// **'TA {value}'**
  String medMeasureBp(String value);

  /// No description provided for @medMeasureDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Mesure supprimée.'**
  String get medMeasureDeleted;

  /// No description provided for @medNoMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mesure enregistrée.'**
  String get medNoMeasure;

  /// No description provided for @medDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Documents & ordonnances'**
  String get medDocuments;

  /// No description provided for @medAddDocument.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un document'**
  String get medAddDocument;

  /// No description provided for @medDocument.
  ///
  /// In fr, this message translates to:
  /// **'Document'**
  String get medDocument;

  /// No description provided for @medDocumentDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Document supprimé.'**
  String get medDocumentDeleted;

  /// No description provided for @medNoDocument.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document ajouté.'**
  String get medNoDocument;

  /// No description provided for @medConsultationsDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Consultations (médecin)'**
  String get medConsultationsDoctor;

  /// No description provided for @medAuthorDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Médecin'**
  String get medAuthorDoctor;

  /// No description provided for @medAuthorParent.
  ///
  /// In fr, this message translates to:
  /// **'Parent'**
  String get medAuthorParent;

  /// No description provided for @medDoctorName.
  ///
  /// In fr, this message translates to:
  /// **'Dr {name}'**
  String medDoctorName(String name);

  /// No description provided for @medExamLine.
  ///
  /// In fr, this message translates to:
  /// **'Examen : {text}'**
  String medExamLine(String text);

  /// No description provided for @medDiagnosisLine.
  ///
  /// In fr, this message translates to:
  /// **'Diagnostic : {text}'**
  String medDiagnosisLine(String text);

  /// No description provided for @medPlanLine.
  ///
  /// In fr, this message translates to:
  /// **'Plan : {text}'**
  String medPlanLine(String text);

  /// No description provided for @medMeasuresLine.
  ///
  /// In fr, this message translates to:
  /// **'Mesures : {text}'**
  String medMeasuresLine(String text);

  /// No description provided for @medPrescriptionLine.
  ///
  /// In fr, this message translates to:
  /// **'Ordonnance : {text}'**
  String medPrescriptionLine(String text);

  /// No description provided for @medNoConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Aucune consultation enregistrée.'**
  String get medNoConsultation;

  /// No description provided for @medPrescriptionsDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Ordonnances (médecin)'**
  String get medPrescriptionsDoctor;

  /// No description provided for @medNoPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ordonnance du médecin.'**
  String get medNoPrescription;

  /// No description provided for @medImage.
  ///
  /// In fr, this message translates to:
  /// **'Image'**
  String get medImage;

  /// No description provided for @medDownloadStarted.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement lancé.'**
  String get medDownloadStarted;

  /// No description provided for @medAttentionPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points d’attention'**
  String get medAttentionPoints;

  /// No description provided for @medParentAntecedents.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents familiaux'**
  String get medParentAntecedents;

  /// No description provided for @medNoData.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée.'**
  String get medNoData;

  /// No description provided for @medAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get medAdd;

  /// No description provided for @medNotEditable.
  ///
  /// In fr, this message translates to:
  /// **'Non modifiable'**
  String get medNotEditable;

  /// No description provided for @medOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get medOpen;

  /// No description provided for @medEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get medEdit;

  /// No description provided for @medDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get medDelete;

  /// No description provided for @medDeleteConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cet élément ?'**
  String get medDeleteConfirmTitle;

  /// No description provided for @medDeleteConfirmBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.'**
  String get medDeleteConfirmBody;

  /// No description provided for @medCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get medCancel;

  /// No description provided for @medEditAllergy.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’allergie'**
  String get medEditAllergy;

  /// No description provided for @medAllergyName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l’allergie'**
  String get medAllergyName;

  /// No description provided for @medSeverity.
  ///
  /// In fr, this message translates to:
  /// **'Sévérité'**
  String get medSeverity;

  /// No description provided for @medNotesOptional.
  ///
  /// In fr, this message translates to:
  /// **'Notes (facultatif)'**
  String get medNotesOptional;

  /// No description provided for @medSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get medSave;

  /// No description provided for @medAllergyAdded.
  ///
  /// In fr, this message translates to:
  /// **'Allergie ajoutée.'**
  String get medAllergyAdded;

  /// No description provided for @medAllergyUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Allergie mise à jour.'**
  String get medAllergyUpdated;

  /// No description provided for @medEditObservation.
  ///
  /// In fr, this message translates to:
  /// **'Modifier observation'**
  String get medEditObservation;

  /// No description provided for @medEditAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Modifier antécédent'**
  String get medEditAntecedent;

  /// No description provided for @medChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get medChange;

  /// No description provided for @medDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get medDescription;

  /// No description provided for @medNoteAdded.
  ///
  /// In fr, this message translates to:
  /// **'Note ajoutée.'**
  String get medNoteAdded;

  /// No description provided for @medNoteUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Note mise à jour.'**
  String get medNoteUpdated;

  /// No description provided for @medEditMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la mesure'**
  String get medEditMeasure;

  /// No description provided for @medWeightKg.
  ///
  /// In fr, this message translates to:
  /// **'Poids (kg)'**
  String get medWeightKg;

  /// No description provided for @medHeightCm.
  ///
  /// In fr, this message translates to:
  /// **'Taille (cm)'**
  String get medHeightCm;

  /// No description provided for @medHeadCm.
  ///
  /// In fr, this message translates to:
  /// **'Périmètre crânien (cm)'**
  String get medHeadCm;

  /// No description provided for @medTempC.
  ///
  /// In fr, this message translates to:
  /// **'Température (°C)'**
  String get medTempC;

  /// No description provided for @medSpo2.
  ///
  /// In fr, this message translates to:
  /// **'Saturation O₂ (%)'**
  String get medSpo2;

  /// No description provided for @medBloodPressure.
  ///
  /// In fr, this message translates to:
  /// **'Tension artérielle'**
  String get medBloodPressure;

  /// No description provided for @medMeasureUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Mesure mise à jour.'**
  String get medMeasureUpdated;

  /// No description provided for @medSeverityLow.
  ///
  /// In fr, this message translates to:
  /// **'Faible'**
  String get medSeverityLow;

  /// No description provided for @medSeverityModerate.
  ///
  /// In fr, this message translates to:
  /// **'Modérée'**
  String get medSeverityModerate;

  /// No description provided for @medSeveritySevere.
  ///
  /// In fr, this message translates to:
  /// **'Sévère'**
  String get medSeveritySevere;

  /// No description provided for @medImageError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’afficher cette image.'**
  String get medImageError;

  /// No description provided for @medCondNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get medCondNone;

  /// No description provided for @medCondHypertension.
  ///
  /// In fr, this message translates to:
  /// **'Hypertension (tension)'**
  String get medCondHypertension;

  /// No description provided for @medCondDiabetes.
  ///
  /// In fr, this message translates to:
  /// **'Diabète'**
  String get medCondDiabetes;

  /// No description provided for @medCondAsthma.
  ///
  /// In fr, this message translates to:
  /// **'Asthme'**
  String get medCondAsthma;

  /// No description provided for @medCondHeart.
  ///
  /// In fr, this message translates to:
  /// **'Maladie cardiaque'**
  String get medCondHeart;

  /// No description provided for @medCondCholesterol.
  ///
  /// In fr, this message translates to:
  /// **'Cholestérol'**
  String get medCondCholesterol;

  /// No description provided for @medCondKidney.
  ///
  /// In fr, this message translates to:
  /// **'Maladie rénale'**
  String get medCondKidney;

  /// No description provided for @medCondCancer.
  ///
  /// In fr, this message translates to:
  /// **'Cancer'**
  String get medCondCancer;

  /// No description provided for @medFamilyNoneError.
  ///
  /// In fr, this message translates to:
  /// **'Choisis au moins un antécédent ou « Aucune » pour Maman ou Papa.'**
  String get medFamilyNoneError;

  /// No description provided for @medParentAntecedentsSaved.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents familiaux enregistrés.'**
  String get medParentAntecedentsSaved;

  /// No description provided for @medHistoryEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun antécédent médical pour le moment.\nLes consultations, ordonnances et allergies apparaîtront ici.'**
  String get medHistoryEmpty;

  /// No description provided for @medConsultations.
  ///
  /// In fr, this message translates to:
  /// **'Consultations'**
  String get medConsultations;

  /// No description provided for @medConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Consultation'**
  String get medConsultation;

  /// No description provided for @medPrescriptions.
  ///
  /// In fr, this message translates to:
  /// **'Ordonnances'**
  String get medPrescriptions;

  /// No description provided for @medPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Prescription'**
  String get medPrescription;

  /// No description provided for @medTreatments.
  ///
  /// In fr, this message translates to:
  /// **'Traitements'**
  String get medTreatments;

  /// No description provided for @medTreatment.
  ///
  /// In fr, this message translates to:
  /// **'Traitement'**
  String get medTreatment;

  /// No description provided for @medChildAntecedents.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents de l\'enfant'**
  String get medChildAntecedents;

  /// No description provided for @medAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Antécédent'**
  String get medAntecedent;

  /// No description provided for @medObservation.
  ///
  /// In fr, this message translates to:
  /// **'Observation'**
  String get medObservation;

  /// No description provided for @medDeclaredBy.
  ///
  /// In fr, this message translates to:
  /// **'Déclaré par {author}'**
  String medDeclaredBy(String author);

  /// No description provided for @medFamilyHelpEditing.
  ///
  /// In fr, this message translates to:
  /// **'Choisis Maman ou Papa, puis coche les antécédents présents. Coche « Aucune » si rien.'**
  String get medFamilyHelpEditing;

  /// No description provided for @medFamilyHelpSaved.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents enregistrés pour Maman et Papa.'**
  String get medFamilyHelpSaved;

  /// No description provided for @medNoFamilyAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun antécédent familial déclaré.'**
  String get medNoFamilyAntecedent;

  /// No description provided for @medOtherAntecedentHint.
  ///
  /// In fr, this message translates to:
  /// **'Autre antécédent (facultatif)'**
  String get medOtherAntecedentHint;

  /// No description provided for @medMother.
  ///
  /// In fr, this message translates to:
  /// **'Maman'**
  String get medMother;

  /// No description provided for @medFather.
  ///
  /// In fr, this message translates to:
  /// **'Papa'**
  String get medFather;

  /// No description provided for @medNotFilled.
  ///
  /// In fr, this message translates to:
  /// **'Non renseigné'**
  String get medNotFilled;

  /// No description provided for @medNoParentAntecedent.
  ///
  /// In fr, this message translates to:
  /// **'Aucun antécédent déclaré.'**
  String get medNoParentAntecedent;

  /// No description provided for @medBirthDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance'**
  String get medBirthDate;

  /// No description provided for @medPickFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir depuis la galerie'**
  String get medPickFromGallery;

  /// No description provided for @medTakePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get medTakePhoto;

  /// No description provided for @medImageLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger l’image.'**
  String get medImageLoadError;

  /// No description provided for @medBirthDateRequired.
  ///
  /// In fr, this message translates to:
  /// **'Date de naissance requise.'**
  String get medBirthDateRequired;

  /// No description provided for @medSelectGenderError.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez le genre.'**
  String get medSelectGenderError;

  /// No description provided for @medUpdateError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour.'**
  String get medUpdateError;

  /// No description provided for @medCreateError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la création.'**
  String get medCreateError;

  /// No description provided for @medEditChild.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’enfant'**
  String get medEditChild;

  /// No description provided for @medNewChild.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel enfant'**
  String get medNewChild;

  /// No description provided for @medFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get medFirstName;

  /// No description provided for @medFirstNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Prénom requis'**
  String get medFirstNameRequired;

  /// No description provided for @medLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get medLastName;

  /// No description provided for @medLastNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom requis'**
  String get medLastNameRequired;

  /// No description provided for @medSelectDate.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une date'**
  String get medSelectDate;

  /// No description provided for @medGender.
  ///
  /// In fr, this message translates to:
  /// **'Genre'**
  String get medGender;

  /// No description provided for @medBoy.
  ///
  /// In fr, this message translates to:
  /// **'Garçon'**
  String get medBoy;

  /// No description provided for @medGirl.
  ///
  /// In fr, this message translates to:
  /// **'Fille'**
  String get medGirl;

  /// No description provided for @medSelectGender.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner le genre'**
  String get medSelectGender;

  /// No description provided for @medBloodGroupOptional.
  ///
  /// In fr, this message translates to:
  /// **'Groupe sanguin (optionnel)'**
  String get medBloodGroupOptional;

  /// No description provided for @medSelectBloodGroup.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner un groupe'**
  String get medSelectBloodGroup;

  /// No description provided for @medSaving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get medSaving;

  /// No description provided for @medCreating.
  ///
  /// In fr, this message translates to:
  /// **'Création…'**
  String get medCreating;

  /// No description provided for @medCreateProfile.
  ///
  /// In fr, this message translates to:
  /// **'Créer le profil'**
  String get medCreateProfile;

  /// No description provided for @medDoctorValidationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Validation par le médecin requise'**
  String get medDoctorValidationRequired;

  /// No description provided for @medPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get medPhoto;

  /// No description provided for @kidVaxScheduled.
  ///
  /// In fr, this message translates to:
  /// **'Planifiée'**
  String get kidVaxScheduled;

  /// No description provided for @kidVaxAdministered.
  ///
  /// In fr, this message translates to:
  /// **'Administrée'**
  String get kidVaxAdministered;

  /// No description provided for @kidVaxMissed.
  ///
  /// In fr, this message translates to:
  /// **'Manquée'**
  String get kidVaxMissed;

  /// No description provided for @kidScheduleDone.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get kidScheduleDone;

  /// No description provided for @kidVaccineNotDone.
  ///
  /// In fr, this message translates to:
  /// **'Non fait'**
  String get kidVaccineNotDone;

  /// No description provided for @kidVaccineState.
  ///
  /// In fr, this message translates to:
  /// **'État du vaccin'**
  String get kidVaccineState;

  /// No description provided for @kidVaccineStateHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisis l\'état de ce vaccin'**
  String get kidVaccineStateHint;

  /// No description provided for @kidVaccineDoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Vaccin administré'**
  String get kidVaccineDoneHint;

  /// No description provided for @kidVaccineNotDoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore fait'**
  String get kidVaccineNotDoneHint;

  /// No description provided for @kidVaccineStateSaved.
  ///
  /// In fr, this message translates to:
  /// **'État du vaccin mis à jour'**
  String get kidVaccineStateSaved;

  /// No description provided for @kidTapVaccineState.
  ///
  /// In fr, this message translates to:
  /// **'Appuie sur un vaccin pour changer son état.'**
  String get kidTapVaccineState;

  /// No description provided for @kidDueThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'À faire ce mois-ci'**
  String get kidDueThisMonth;

  /// No description provided for @kidNothingDueThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Aucun vaccin à faire ce mois-ci.'**
  String get kidNothingDueThisMonth;

  /// No description provided for @kidScheduleOverdue.
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get kidScheduleOverdue;

  /// No description provided for @kidScheduleDue.
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get kidScheduleDue;

  /// No description provided for @kidScheduleAtBirth.
  ///
  /// In fr, this message translates to:
  /// **'À la naissance'**
  String get kidScheduleAtBirth;

  /// No description provided for @kidScheduleInMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{Dans {count} mois}}'**
  String kidScheduleInMonths(int count);

  /// No description provided for @kidDocTypePrescription.
  ///
  /// In fr, this message translates to:
  /// **'Ordonnance'**
  String get kidDocTypePrescription;

  /// No description provided for @kidDocTypeAnalysis.
  ///
  /// In fr, this message translates to:
  /// **'Analyse'**
  String get kidDocTypeAnalysis;

  /// No description provided for @kidDocTypeGuide.
  ///
  /// In fr, this message translates to:
  /// **'Guide'**
  String get kidDocTypeGuide;

  /// No description provided for @kidDocTypeResource.
  ///
  /// In fr, this message translates to:
  /// **'Ressource'**
  String get kidDocTypeResource;

  /// No description provided for @kidDocTypeDocument.
  ///
  /// In fr, this message translates to:
  /// **'Document'**
  String get kidDocTypeDocument;

  /// No description provided for @kidSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de l\'enregistrement.'**
  String get kidSaveError;

  /// No description provided for @kidNewVaccine.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau vaccin'**
  String get kidNewVaccine;

  /// No description provided for @kidEditVaccine.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le vaccin'**
  String get kidEditVaccine;

  /// No description provided for @kidVaccineName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du vaccin'**
  String get kidVaccineName;

  /// No description provided for @kidNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom requis'**
  String get kidNameRequired;

  /// No description provided for @kidStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get kidStatus;

  /// No description provided for @kidScheduledDate.
  ///
  /// In fr, this message translates to:
  /// **'Date prévue'**
  String get kidScheduledDate;

  /// No description provided for @kidAdministeredDate.
  ///
  /// In fr, this message translates to:
  /// **'Date administrée'**
  String get kidAdministeredDate;

  /// No description provided for @kidNoDate.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get kidNoDate;

  /// No description provided for @kidSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get kidSave;

  /// No description provided for @kidUpdate.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get kidUpdate;

  /// No description provided for @kidNewMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle mesure'**
  String get kidNewMeasure;

  /// No description provided for @kidWeightKg.
  ///
  /// In fr, this message translates to:
  /// **'Poids (kg)'**
  String get kidWeightKg;

  /// No description provided for @kidHeightCm.
  ///
  /// In fr, this message translates to:
  /// **'Taille (cm)'**
  String get kidHeightCm;

  /// No description provided for @kidHeadCm.
  ///
  /// In fr, this message translates to:
  /// **'Périmètre crânien (cm)'**
  String get kidHeadCm;

  /// No description provided for @kidTemperatureC.
  ///
  /// In fr, this message translates to:
  /// **'Température (°C)'**
  String get kidTemperatureC;

  /// No description provided for @kidSpo2Percent.
  ///
  /// In fr, this message translates to:
  /// **'Saturation O₂ (%)'**
  String get kidSpo2Percent;

  /// No description provided for @kidBloodPressure.
  ///
  /// In fr, this message translates to:
  /// **'Tension artérielle'**
  String get kidBloodPressure;

  /// No description provided for @kidMeasureDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de la mesure'**
  String get kidMeasureDate;

  /// No description provided for @kidInvalidValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur invalide'**
  String get kidInvalidValue;

  /// No description provided for @kidAddMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une mesure'**
  String get kidAddMeasure;

  /// No description provided for @kidWhoNeedsProfile.
  ///
  /// In fr, this message translates to:
  /// **'Précisez la date de naissance et le genre dans l’édition du profil pour afficher les percentiles OMS.'**
  String get kidWhoNeedsProfile;

  /// No description provided for @kidNoMeasureBody.
  ///
  /// In fr, this message translates to:
  /// **'Poids et taille, notés à chaque visite : la courbe de croissance se dessine dès la deuxième mesure.'**
  String get kidNoMeasureBody;

  /// No description provided for @kidAddFirstMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la première mesure'**
  String get kidAddFirstMeasure;

  /// No description provided for @kidNeedTwoMeasures.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins 2 mesures pour afficher la courbe de croissance.'**
  String get kidNeedTwoMeasures;

  /// No description provided for @kidMeasureHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique des mesures'**
  String get kidMeasureHistory;

  /// No description provided for @kidTemperature.
  ///
  /// In fr, this message translates to:
  /// **'Température'**
  String get kidTemperature;

  /// No description provided for @kidBloodPressureShort.
  ///
  /// In fr, this message translates to:
  /// **'Tension'**
  String get kidBloodPressureShort;

  /// No description provided for @kidWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get kidWeight;

  /// No description provided for @kidHeight.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get kidHeight;

  /// No description provided for @kidHeadCircumference.
  ///
  /// In fr, this message translates to:
  /// **'Périmètre crânien'**
  String get kidHeadCircumference;

  /// No description provided for @kidBmi.
  ///
  /// In fr, this message translates to:
  /// **'IMC'**
  String get kidBmi;

  /// No description provided for @kidMonthsShort.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{{count} mois}}'**
  String kidMonthsShort(int count);

  /// No description provided for @kidChild.
  ///
  /// In fr, this message translates to:
  /// **'Enfant'**
  String get kidChild;

  /// No description provided for @kidWhoPercentiles.
  ///
  /// In fr, this message translates to:
  /// **'Percentiles OMS (P3 · P50 · P97)'**
  String get kidWhoPercentiles;

  /// No description provided for @kidP3P97Band.
  ///
  /// In fr, this message translates to:
  /// **'Bande P3–P97'**
  String get kidP3P97Band;

  /// No description provided for @kidHeadShort.
  ///
  /// In fr, this message translates to:
  /// **'PC'**
  String get kidHeadShort;

  /// No description provided for @kidBloodPressureAbbr.
  ///
  /// In fr, this message translates to:
  /// **'TA'**
  String get kidBloodPressureAbbr;

  /// No description provided for @growthAlertTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alerte de croissance'**
  String get growthAlertTitle;

  /// No description provided for @growthLevelCritical.
  ///
  /// In fr, this message translates to:
  /// **'À vérifier rapidement'**
  String get growthLevelCritical;

  /// No description provided for @growthLevelRequired.
  ///
  /// In fr, this message translates to:
  /// **'Avis médical conseillé'**
  String get growthLevelRequired;

  /// No description provided for @growthLevelWarning.
  ///
  /// In fr, this message translates to:
  /// **'À surveiller'**
  String get growthLevelWarning;

  /// No description provided for @growthLevelAdvised.
  ///
  /// In fr, this message translates to:
  /// **'Point de vigilance'**
  String get growthLevelAdvised;

  /// No description provided for @growthLevelNormal.
  ///
  /// In fr, this message translates to:
  /// **'Dans les normes'**
  String get growthLevelNormal;

  /// No description provided for @growthTriageHyperLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille nettement au-dessus des courbes'**
  String get growthTriageHyperLabel;

  /// No description provided for @growthTriageHyperMsg.
  ///
  /// In fr, this message translates to:
  /// **'La taille de ton enfant dépasse nettement les courbes de référence. Pas d’inquiétude : montre cette mesure à ton médecin pour la confirmer.'**
  String get growthTriageHyperMsg;

  /// No description provided for @growthTriageStaturalNecessaryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille en dessous des courbes'**
  String get growthTriageStaturalNecessaryLabel;

  /// No description provided for @growthTriageStaturalNecessaryMsg.
  ///
  /// In fr, this message translates to:
  /// **'La taille de ton enfant est inférieure aux courbes de référence. Il est conseillé d’en parler à ton médecin.'**
  String get growthTriageStaturalNecessaryMsg;

  /// No description provided for @growthTriageWastingLabel.
  ///
  /// In fr, this message translates to:
  /// **'Poids en dessous des courbes'**
  String get growthTriageWastingLabel;

  /// No description provided for @growthTriageWastingMsg.
  ///
  /// In fr, this message translates to:
  /// **'Le poids de ton enfant est inférieur aux courbes de référence. Parles-en avec ton médecin.'**
  String get growthTriageWastingMsg;

  /// No description provided for @growthTriageOverweightLabel.
  ///
  /// In fr, this message translates to:
  /// **'IMC au-dessus des courbes'**
  String get growthTriageOverweightLabel;

  /// No description provided for @growthTriageOverweightMsg.
  ///
  /// In fr, this message translates to:
  /// **'L’IMC de ton enfant est supérieur aux courbes de référence. À surveiller avec ton médecin.'**
  String get growthTriageOverweightMsg;

  /// No description provided for @growthTriageStaturalWatchLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille légèrement en dessous'**
  String get growthTriageStaturalWatchLabel;

  /// No description provided for @growthTriageStaturalWatchMsg.
  ///
  /// In fr, this message translates to:
  /// **'La taille de ton enfant est un peu en dessous de la référence. Simple point à surveiller lors du prochain contrôle.'**
  String get growthTriageStaturalWatchMsg;

  /// No description provided for @growthTriageOutlierLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mesure à vérifier'**
  String get growthTriageOutlierLabel;

  /// No description provided for @growthTriageOutlierMsg.
  ///
  /// In fr, this message translates to:
  /// **'Cette mesure semble inhabituelle. Vérifie la saisie (taille, poids) avant de la confirmer avec ton médecin.'**
  String get growthTriageOutlierMsg;

  /// No description provided for @growthPcCriticalLabel.
  ///
  /// In fr, this message translates to:
  /// **'Périmètre crânien à vérifier'**
  String get growthPcCriticalLabel;

  /// No description provided for @growthPcCriticalMsg.
  ///
  /// In fr, this message translates to:
  /// **'Le périmètre crânien de ton enfant s’écarte nettement de la référence. Pas d’inquiétude : montre cette mesure à ton médecin.'**
  String get growthPcCriticalMsg;

  /// No description provided for @growthPcWarningLabel.
  ///
  /// In fr, this message translates to:
  /// **'Périmètre crânien à surveiller'**
  String get growthPcWarningLabel;

  /// No description provided for @growthPcWarningMsg.
  ///
  /// In fr, this message translates to:
  /// **'Le périmètre crânien de ton enfant s’écarte de la référence. À vérifier avec ton médecin.'**
  String get growthPcWarningMsg;

  /// No description provided for @growthNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'{name} : {message}'**
  String growthNotifBody(String name, String message);

  /// No description provided for @growthMeasureOfDate.
  ///
  /// In fr, this message translates to:
  /// **'Mesure du {date}'**
  String growthMeasureOfDate(String date);

  /// No description provided for @growthBandShiftMsg.
  ///
  /// In fr, this message translates to:
  /// **'Écart inhabituel par rapport à la mesure précédente ({indicator}). À vérifier avec ton médecin.'**
  String growthBandShiftMsg(String indicator);

  /// No description provided for @kidFilePreviewUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Ce type de fichier ne peut pas être prévisualisé.'**
  String get kidFilePreviewUnsupported;

  /// No description provided for @kidErrorDetail.
  ///
  /// In fr, this message translates to:
  /// **'Erreur: {error}'**
  String kidErrorDetail(String error);

  /// No description provided for @kidDownloadDone.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement terminé.'**
  String get kidDownloadDone;

  /// No description provided for @kidDownloadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement impossible : {error}'**
  String kidDownloadFailed(String error);

  /// No description provided for @kidAddDocument.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un document'**
  String get kidAddDocument;

  /// No description provided for @kidNoDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Aucun document'**
  String get kidNoDocuments;

  /// No description provided for @kidNoDocumentsBody.
  ///
  /// In fr, this message translates to:
  /// **'Ordonnances, analyses, comptes rendus : gardez-les ici, à portée de main pendant les consultations.'**
  String get kidNoDocumentsBody;

  /// No description provided for @kidDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get kidDownload;

  /// No description provided for @kidAddVaccine.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un vaccin'**
  String get kidAddVaccine;

  /// No description provided for @kidRecommendedVaccines.
  ///
  /// In fr, this message translates to:
  /// **'Vaccins recommandés'**
  String get kidRecommendedVaccines;

  /// No description provided for @kidNoVaccines.
  ///
  /// In fr, this message translates to:
  /// **'Aucun vaccin enregistré'**
  String get kidNoVaccines;

  /// No description provided for @kidNoVaccinesBody.
  ///
  /// In fr, this message translates to:
  /// **'Notez les vaccins faits et à venir : vous recevrez un rappel avant chaque échéance.'**
  String get kidNoVaccinesBody;

  /// No description provided for @kidAlreadyGiven.
  ///
  /// In fr, this message translates to:
  /// **'Déjà administrés'**
  String get kidAlreadyGiven;

  /// No description provided for @kidDoctorRecord.
  ///
  /// In fr, this message translates to:
  /// **'Dossier du médecin'**
  String get kidDoctorRecord;

  /// No description provided for @kidAgeDueOn.
  ///
  /// In fr, this message translates to:
  /// **'{age} · dû le {date}'**
  String kidAgeDueOn(String age, String date);

  /// No description provided for @kidTotalDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{{count} jours}}'**
  String kidTotalDays(int count);

  /// No description provided for @kidAgeDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 jour} =1{1 jour} other{{count} jours}}'**
  String kidAgeDays(int count);

  /// No description provided for @kidAgeMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, other{{count} mois}}'**
  String kidAgeMonths(int count);

  /// No description provided for @kidAgeYears.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 an} other{{count} ans}}'**
  String kidAgeYears(int count);

  /// No description provided for @kidOneRecordPerChild.
  ///
  /// In fr, this message translates to:
  /// **'Un carnet par enfant'**
  String get kidOneRecordPerChild;

  /// No description provided for @kidRecordsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 carnet} other{{count} carnets}}'**
  String kidRecordsCount(int count);

  /// No description provided for @kidMyChildren.
  ///
  /// In fr, this message translates to:
  /// **'Mes enfants'**
  String get kidMyChildren;

  /// No description provided for @kidNoChildren.
  ///
  /// In fr, this message translates to:
  /// **'Aucun enfant pour le moment.\nAjoutez votre premier profil enfant.'**
  String get kidNoChildren;

  /// No description provided for @kidValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validé'**
  String get kidValidated;

  /// No description provided for @kidPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get kidPending;

  /// No description provided for @kidAddChild.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un enfant'**
  String get kidAddChild;

  /// No description provided for @kidCreateRecord.
  ///
  /// In fr, this message translates to:
  /// **'Créer un nouveau carnet'**
  String get kidCreateRecord;

  /// No description provided for @kidPickFileFirst.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez d\'abord un fichier ou une photo.'**
  String get kidPickFileFirst;

  /// No description provided for @kidTitleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Titre requis.'**
  String get kidTitleRequired;

  /// No description provided for @kidUploadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de l\'envoi : {error}'**
  String kidUploadError(String error);

  /// No description provided for @kidPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get kidPhoto;

  /// No description provided for @kidFile.
  ///
  /// In fr, this message translates to:
  /// **'Fichier'**
  String get kidFile;

  /// No description provided for @kidSourcePhoto.
  ///
  /// In fr, this message translates to:
  /// **'photo'**
  String get kidSourcePhoto;

  /// No description provided for @kidSourceFile.
  ///
  /// In fr, this message translates to:
  /// **'fichier'**
  String get kidSourceFile;

  /// No description provided for @kidDocumentType.
  ///
  /// In fr, this message translates to:
  /// **'Type de document'**
  String get kidDocumentType;

  /// No description provided for @kidTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get kidTitle;

  /// No description provided for @kidUploading.
  ///
  /// In fr, this message translates to:
  /// **'Envoi…'**
  String get kidUploading;

  /// No description provided for @kidSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get kidSend;

  /// No description provided for @kidMedicalRecord.
  ///
  /// In fr, this message translates to:
  /// **'Dossier médical'**
  String get kidMedicalRecord;

  /// No description provided for @kidEditProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get kidEditProfile;

  /// No description provided for @kidTabHistory.
  ///
  /// In fr, this message translates to:
  /// **'Antécédents'**
  String get kidTabHistory;

  /// No description provided for @kidTabGrowth.
  ///
  /// In fr, this message translates to:
  /// **'Croissance'**
  String get kidTabGrowth;

  /// No description provided for @kidTabDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Documents'**
  String get kidTabDocuments;

  /// No description provided for @cntHowToTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode d’emploi'**
  String get cntHowToTitle;

  /// No description provided for @cntHowToSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment utiliser l’application'**
  String get cntHowToSubtitle;

  /// No description provided for @cntHowToIntro.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans votre espace médical familial. Voici un aperçu simple pour profiter de toutes nos fonctionnalités.'**
  String get cntHowToIntro;

  /// No description provided for @cntHowToStep1Title.
  ///
  /// In fr, this message translates to:
  /// **'1. Créer votre compte'**
  String get cntHowToStep1Title;

  /// No description provided for @cntHowToStep1Body.
  ///
  /// In fr, this message translates to:
  /// **'Inscrivez-vous avec votre adresse e-mail et un mot de passe sécurisé, puis vérifiez votre e-mail en cliquant sur le lien reçu. Connectez-vous ensuite pour accéder à votre espace personnel.'**
  String get cntHowToStep1Body;

  /// No description provided for @cntHowToStep2Title.
  ///
  /// In fr, this message translates to:
  /// **'2. Ajouter vos enfants'**
  String get cntHowToStep2Title;

  /// No description provided for @cntHowToStep2Body.
  ///
  /// In fr, this message translates to:
  /// **'Depuis l\'onglet « Enfants », appuyez sur « + » pour créer le profil de votre enfant : nom, prénom, date de naissance et sexe. Vous pourrez ensuite suivre sa santé en détail.'**
  String get cntHowToStep2Body;

  /// No description provided for @cntHowToStep3Title.
  ///
  /// In fr, this message translates to:
  /// **'3. Suivre la croissance'**
  String get cntHowToStep3Title;

  /// No description provided for @cntHowToStep3Body.
  ///
  /// In fr, this message translates to:
  /// **'Dans le dossier de votre enfant, ajoutez régulièrement son poids, sa taille et son périmètre crânien. Les courbes de croissance se mettent à jour automatiquement et vous alertent en cas d\'anomalie.'**
  String get cntHowToStep3Body;

  /// No description provided for @cntHowToStep4Title.
  ///
  /// In fr, this message translates to:
  /// **'4. Gérer les vaccinations'**
  String get cntHowToStep4Title;

  /// No description provided for @cntHowToStep4Body.
  ///
  /// In fr, this message translates to:
  /// **'Retrouvez le calendrier vaccinal recommandé pour chaque âge, cochez les vaccins effectués et recevez des rappels pour les doses à venir.'**
  String get cntHowToStep4Body;

  /// No description provided for @cntHowToStep5Title.
  ///
  /// In fr, this message translates to:
  /// **'5. Consulter le dossier médical'**
  String get cntHowToStep5Title;

  /// No description provided for @cntHowToStep5Body.
  ///
  /// In fr, this message translates to:
  /// **'Accédez aux consultations, ordonnances, documents et notes médicales de votre enfant, centralisés en un seul endroit sécurisé.'**
  String get cntHowToStep5Body;

  /// No description provided for @cntHowToStep6Title.
  ///
  /// In fr, this message translates to:
  /// **'6. Prendre rendez-vous'**
  String get cntHowToStep6Title;

  /// No description provided for @cntHowToStep6Body.
  ///
  /// In fr, this message translates to:
  /// **'Depuis l\'onglet « Rendez-vous », choisissez un créneau disponible et réservez une consultation avec votre médecin en quelques clics.'**
  String get cntHowToStep6Body;

  /// No description provided for @cntHowToStep7Title.
  ///
  /// In fr, this message translates to:
  /// **'7. Regarder vidéos et ressources'**
  String get cntHowToStep7Title;

  /// No description provided for @cntHowToStep7Body.
  ///
  /// In fr, this message translates to:
  /// **'Parcourez la bibliothèque de vidéos éducatives et de ressources PDF. Utilisez la barre de recherche ou les catégories pour trouver le contenu adapté à votre enfant.'**
  String get cntHowToStep7Body;

  /// No description provided for @cntHowToStep8Title.
  ///
  /// In fr, this message translates to:
  /// **'8. Appels vidéo & lives'**
  String get cntHowToStep8Title;

  /// No description provided for @cntHowToStep8Body.
  ///
  /// In fr, this message translates to:
  /// **'Recevez les appels vidéo privés de votre médecin depuis l\'onglet « Appels », et participez aux lives interactifs pour poser vos questions en direct.'**
  String get cntHowToStep8Body;

  /// No description provided for @cntHowToStep9Title.
  ///
  /// In fr, this message translates to:
  /// **'9. Passer au plan Family'**
  String get cntHowToStep9Title;

  /// No description provided for @cntHowToStep9Body.
  ///
  /// In fr, this message translates to:
  /// **'Débloquez les vidéos exclusives, les ressources avancées, le chat avec les médecins et les lives en souscrivant à un plan Family ou Family Plus.'**
  String get cntHowToStep9Body;

  /// No description provided for @cntHowToStep10Title.
  ///
  /// In fr, this message translates to:
  /// **'10. Besoin d\'aide ?'**
  String get cntHowToStep10Title;

  /// No description provided for @cntHowToStep10Body.
  ///
  /// In fr, this message translates to:
  /// **'Si vous avez une question, contactez notre support à l\'adresse : support@medcin.ma. Nous sommes là pour vous aider.'**
  String get cntHowToStep10Body;

  /// No description provided for @cntHowToFooter.
  ///
  /// In fr, this message translates to:
  /// **'Prendre soin de vos enfants, simplement.'**
  String get cntHowToFooter;

  /// No description provided for @cntSubscriptionRequired.
  ///
  /// In fr, this message translates to:
  /// **'Un abonnement actif est requis pour ce contenu.'**
  String get cntSubscriptionRequired;

  /// No description provided for @cntPremiumLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le contenu premium.'**
  String get cntPremiumLoadError;

  /// No description provided for @cntPublicLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le contenu public.'**
  String get cntPublicLoadError;

  /// No description provided for @cntResourceOpenError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir la ressource.'**
  String get cntResourceOpenError;

  /// No description provided for @cntResourceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ressource indisponible.'**
  String get cntResourceUnavailable;

  /// No description provided for @cntVideoUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo indisponible.'**
  String get cntVideoUnavailable;

  /// No description provided for @cntLockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Contenu verrouillé'**
  String get cntLockedTitle;

  /// No description provided for @cntLockedBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité nécessite l’abonnement {plan}.'**
  String cntLockedBody(String plan);

  /// No description provided for @cntLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get cntLater;

  /// No description provided for @cntSeeOffers.
  ///
  /// In fr, this message translates to:
  /// **'Voir les offres'**
  String get cntSeeOffers;

  /// No description provided for @cntPremiumHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos et guides réservés aux abonnés'**
  String get cntPremiumHeaderSubtitle;

  /// No description provided for @cntPublicHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos et ressources gratuites'**
  String get cntPublicHeaderSubtitle;

  /// No description provided for @cntSearchVideoAgeHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une vidéo, un thème, un âge…'**
  String get cntSearchVideoAgeHint;

  /// No description provided for @cntVideos.
  ///
  /// In fr, this message translates to:
  /// **'Vidéos'**
  String get cntVideos;

  /// No description provided for @cntResources.
  ///
  /// In fr, this message translates to:
  /// **'Ressources'**
  String get cntResources;

  /// No description provided for @cntNoPremiumVideos.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo premium disponible'**
  String get cntNoPremiumVideos;

  /// No description provided for @cntNoPremiumResources.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ressource premium disponible'**
  String get cntNoPremiumResources;

  /// No description provided for @cntNoResources.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ressource disponible'**
  String get cntNoResources;

  /// No description provided for @cntNoPremiumMatch.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vidéo premium ne correspond à « {query} ». Essayez un autre mot-clé.'**
  String cntNoPremiumMatch(String query);

  /// No description provided for @cntUnlock.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get cntUnlock;

  /// No description provided for @cntWatch.
  ///
  /// In fr, this message translates to:
  /// **'Regarder'**
  String get cntWatch;

  /// No description provided for @cntResourcesLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les ressources.'**
  String get cntResourcesLoadError;

  /// No description provided for @cntDownloadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec du téléchargement.'**
  String get cntDownloadFailed;

  /// No description provided for @cntLinkUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Lien indisponible.'**
  String get cntLinkUnavailable;

  /// No description provided for @cntResourceNotOnDevice.
  ///
  /// In fr, this message translates to:
  /// **'Ressource introuvable sur cet appareil.'**
  String get cntResourceNotOnDevice;

  /// No description provided for @cntResourceRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Ressource supprimée de cet appareil.'**
  String get cntResourceRemoved;

  /// No description provided for @cntGuidesHeaderSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Guides et documents de votre médecin'**
  String get cntGuidesHeaderSubtitle;

  /// No description provided for @cntDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get cntDelete;

  /// No description provided for @cntOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get cntOpen;

  /// No description provided for @cntDownload.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger'**
  String get cntDownload;

  /// No description provided for @cntPdfDownloadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de télécharger ce document.'**
  String get cntPdfDownloadError;

  /// No description provided for @cntPdfInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n’est pas un PDF valide.'**
  String get cntPdfInvalid;

  /// No description provided for @cntPdfInvalidHint.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez-le avec une application externe ou téléchargez-le.'**
  String get cntPdfInvalidHint;

  /// No description provided for @cntPdfOpening.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture du PDF…'**
  String get cntPdfOpening;

  /// No description provided for @cntPdfOpeningHint.
  ///
  /// In fr, this message translates to:
  /// **'Le document s’ouvre dans un nouvel onglet.'**
  String get cntPdfOpeningHint;

  /// No description provided for @cntPdfOpened.
  ///
  /// In fr, this message translates to:
  /// **'PDF ouvert dans un nouvel onglet.'**
  String get cntPdfOpened;

  /// No description provided for @cntPdfOpenedHint.
  ///
  /// In fr, this message translates to:
  /// **'S’il ne s’affiche pas, rouvrez-le avec le bouton ci-dessous.'**
  String get cntPdfOpenedHint;

  /// No description provided for @cntPdfReopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir le PDF'**
  String get cntPdfReopen;

  /// No description provided for @cntBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get cntBack;

  /// No description provided for @cntPlaybackError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de lecture'**
  String get cntPlaybackError;

  /// No description provided for @cntVideoLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la vidéo. {error}'**
  String cntVideoLoadError(String error);

  /// No description provided for @cntNotificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get cntNotificationsTitle;

  /// No description provided for @cntAllRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout est lu'**
  String get cntAllRead;

  /// No description provided for @cntUnreadNotifications.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 non lue} other{{count} non lues}}'**
  String cntUnreadNotifications(int count);

  /// No description provided for @cntNoNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get cntNoNotifications;

  /// No description provided for @cntNotificationsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de rendez-vous, vaccins et documents arriveront ici.'**
  String get cntNotificationsEmptyBody;

  /// No description provided for @cntTermsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les règles d\'utilisation de l\'application'**
  String get cntTermsSubtitle;

  /// No description provided for @cntTermsBody.
  ///
  /// In fr, this message translates to:
  /// **'## 1. Objet\nL\'application accompagne les familles dans le suivi de la santé des enfants : dossier médical numérique, vaccinations, courbes de croissance, rendez-vous, lives, ateliers et contenus éducatifs.\nElle ne remplace ni un diagnostic ni une consultation en présentiel.\n\n## 2. Compte\nLa création d\'un compte est réservée aux personnes majeures, parents ou tuteurs légaux. Vous vous engagez à fournir des informations exactes et à garder votre mot de passe confidentiel.\nUn compte est strictement personnel : ne le partagez pas.\n\n## 3. Formules\nFree : accès aux contenus gratuits.\nFamily : vidéos et guides exclusifs, 2 lives par mois, dossier médical complet.\nFamily Plus : tout Family, 4 lives par mois, chat avec les médecins et coaching individuel.\nLes formules sont souscrites pour la durée choisie : 1, 3 ou 12 mois.\n\n## 4. Consultations et ateliers\nLe pack consultation comprend un échange vidéo de 15 minutes, une ordonnance et un suivi écrit pendant 1 semaine.\nLes ateliers thématiques sont des sessions de groupe d\'environ 60 minutes. Les places sont confirmées après paiement.\n\n## 5. Paiement\nLes tarifs sont affichés en dirhams (MAD), taxes comprises, sur la page de chaque formule, consultation ou atelier avant tout paiement.\nLe règlement se fait par carte bancaire via la plateforme sécurisée CMI. Chaque paiement est unique : aucun prélèvement automatique et aucun renouvellement sans votre accord.\nL\'application ne stocke jamais vos numéros de carte.\n\n## 6. Rétractation et remboursement\nConformément à la loi 31-08 sur la protection du consommateur, vous disposez d\'un délai de 7 jours pour vous rétracter. Ce délai ne s\'applique plus lorsque vous demandez l\'accès immédiat au contenu numérique et que celui-ci a commencé.\nSi un atelier est annulé par nos soins, il est remboursé intégralement.\nToute demande : support@medcin.ma.\n\n## 7. Urgences médicales\nL\'application n\'est pas un service d\'urgence. En cas de danger immédiat pour votre enfant, contactez le SAMU (141) ou rendez-vous aux urgences les plus proches.\n\n## 8. Engagements d\'usage\nVous vous engagez à ne pas publier de contenu injurieux, illégal ou contraire au secret médical, notamment pendant les lives, et à respecter les autres familles et les professionnels de santé.\nTout manquement peut entraîner la suspension du compte.\n\n## 9. Propriété intellectuelle\nLes vidéos, guides, fiches et textes de l\'application sont protégés. Ils sont réservés à un usage personnel et familial : toute reproduction, revente ou diffusion publique est interdite.\n\n## 10. Responsabilité\nLes informations fournies sont éducatives et générales : elles ne constituent pas une prescription. Les décisions médicales concernant votre enfant relèvent du médecin qui le suit.\n\n## 11. Suspension et résiliation\nVous pouvez supprimer votre compte à tout moment depuis votre profil. Nous pouvons suspendre un compte en cas de non-respect des présentes conditions ou d\'impayé.\n\n## 12. Droit applicable et contact\nCes conditions sont soumises au droit marocain. Pour toute question : support@medcin.ma.\n'**
  String get cntTermsBody;

  /// No description provided for @cntPrivacySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Politique de protection de vos données'**
  String get cntPrivacySubtitle;

  /// No description provided for @cntPrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'## 1. Qui sommes-nous ?\nL\'application est un espace médical familial permettant de suivre la santé de vos enfants : profils enfants, rendez-vous, vaccinations, courbes de croissance, documents médicaux, vidéos éducatives, consultations et abonnements.\n\n## 2. Données collectées\nNous collectons uniquement les données nécessaires au bon fonctionnement du service :\nIdentité : nom, email et mot de passe (chiffré).\nDonnées de santé déclarées : informations santé des enfants (vaccinations, mesures de croissance, documents médicaux) que vous nous transmettez volontairement.\nDonnées d\'utilisation : échanges avec le service client et préférences de navigation.\n\n## 3. Finalités du traitement\nVos données sont utilisées pour :\nCréer et gérer votre compte.\nAssurer le suivi médical de vos enfants (carnet de santé numérique).\nGérer vos abonnements et facturations.\nVous envoyer des notifications liées à votre activité.\nAméliorer nos services et notre expérience utilisateur.\n\n## 4. Base légale\nLe traitement de vos données repose sur :\nVotre consentement lors de la création du compte.\nL\'exécution du contrat de service que vous acceptez en vous inscrivant.\n\n## 5. Conservation des données\nVos données sont conservées aussi longtemps que nécessaire à la fourniture du service. À la suppression de votre compte, vos données sont supprimées ou anonymisées dans un délai maximal de 30 jours, sauf obligation légale contraire.\n\n## 6. Partage des données\nVos données ne sont jamais vendues à des tiers. Elles peuvent être partagées uniquement avec des prestataires techniques (hébergement, paiement, notifications) agissant sous notre contrôle et dans le respect de la confidentialité.\n\n## 7. Sécurité\nNous mettons en œuvre des mesures techniques et organisationnelles pour protéger vos données : chiffrement des mots de passe, connexion sécurisée (HTTPS), contrôle d\'accès strict et audits réguliers.\n\n## 8. Vos droits\nConformément à la loi 09-08 (Maroc) et au RGPD (UE), vous disposez des droits suivants :\nDroit d\'accès, de rectification et d\'effacement.\nDroit à la portabilité de vos données.\nDroit d\'opposition ou de limitation du traitement.\nDroit de retirer votre consentement à tout moment.\n\n## 9. Contact\nPour toute question ou demande relative à vos données personnelles, contactez-nous à : support@medcin.ma.\n\n## 10. Modifications\nLa présente politique peut être mise à jour. Toute modification significative vous sera notifiée via l\'application.\n'**
  String get cntPrivacyBody;

  /// No description provided for @cntLegalLastUpdatedDefault.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : décembre 2026'**
  String get cntLegalLastUpdatedDefault;

  /// No description provided for @cntLegalUpdatedOn.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour le {date}'**
  String cntLegalUpdatedOn(String date);

  /// No description provided for @cntSizeMb.
  ///
  /// In fr, this message translates to:
  /// **'{size} MB'**
  String cntSizeMb(String size);

  /// No description provided for @bkLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement.'**
  String get bkLoadError;

  /// No description provided for @bkSlotsLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les créneaux.'**
  String get bkSlotsLoadError;

  /// No description provided for @bkChooseDate.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get bkChooseDate;

  /// No description provided for @bkChooseDateWeekdays.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date (lun-ven)'**
  String get bkChooseDateWeekdays;

  /// No description provided for @bkModeCabinet.
  ///
  /// In fr, this message translates to:
  /// **'Au cabinet'**
  String get bkModeCabinet;

  /// No description provided for @bkModeOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get bkModeOnline;

  /// No description provided for @bkModeOnlineSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'500 DH · visio'**
  String get bkModeOnlineSubtitle;

  /// No description provided for @bkModeCabinetSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'400 DH · sur place'**
  String get bkModeCabinetSubtitle;

  /// No description provided for @bkSelectChild.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez un enfant.'**
  String get bkSelectChild;

  /// No description provided for @bkPickDateAndSlot.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une date et un créneau disponible.'**
  String get bkPickDateAndSlot;

  /// No description provided for @bkDateMustBeFuture.
  ///
  /// In fr, this message translates to:
  /// **'La date doit être dans le futur.'**
  String get bkDateMustBeFuture;

  /// No description provided for @bkPaymentLinkUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Lien de paiement indisponible.'**
  String get bkPaymentLinkUnavailable;

  /// No description provided for @bkPaymentPageOpenError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir la page de paiement.'**
  String get bkPaymentPageOpenError;

  /// No description provided for @bkAppointmentConfirmedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous confirmé'**
  String get bkAppointmentConfirmedTitle;

  /// No description provided for @bkAppointmentPaidMessage.
  ///
  /// In fr, this message translates to:
  /// **'Paiement de {amount} DH accepté ({mode}). Vous recevrez un rappel avant la consultation.'**
  String bkAppointmentPaidMessage(int amount, String mode);

  /// No description provided for @bkRequestSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Enfant, date et créneau en quelques gestes'**
  String get bkRequestSubtitle;

  /// No description provided for @bkAddChildFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez d\'abord un enfant à votre compte pour prendre rendez-vous.'**
  String get bkAddChildFirst;

  /// No description provided for @bkFieldChild.
  ///
  /// In fr, this message translates to:
  /// **'Enfant'**
  String get bkFieldChild;

  /// No description provided for @bkAppointmentType.
  ///
  /// In fr, this message translates to:
  /// **'Type de rendez-vous'**
  String get bkAppointmentType;

  /// No description provided for @bkTypeNewborn.
  ///
  /// In fr, this message translates to:
  /// **'Accueil du nouveau-né et prise en charge'**
  String get bkTypeNewborn;

  /// No description provided for @bkTypeBreastfeeding.
  ///
  /// In fr, this message translates to:
  /// **'Aide à l\'allaitement maternel'**
  String get bkTypeBreastfeeding;

  /// No description provided for @bkTypeConstipation.
  ///
  /// In fr, this message translates to:
  /// **'Constipation et fuites involontaires'**
  String get bkTypeConstipation;

  /// No description provided for @bkTypeGrowthDelay.
  ///
  /// In fr, this message translates to:
  /// **'Retard de croissance'**
  String get bkTypeGrowthDelay;

  /// No description provided for @bkTypeEnuresis.
  ///
  /// In fr, this message translates to:
  /// **'Énurésie (pipi au lit)'**
  String get bkTypeEnuresis;

  /// No description provided for @bkTypeSpeechDelay.
  ///
  /// In fr, this message translates to:
  /// **'Retard de parole'**
  String get bkTypeSpeechDelay;

  /// No description provided for @bkTypeFoodDiversity.
  ///
  /// In fr, this message translates to:
  /// **'Diversification alimentaire'**
  String get bkTypeFoodDiversity;

  /// No description provided for @bkTypeAutism.
  ///
  /// In fr, this message translates to:
  /// **'Trouble du spectre de l\'autisme'**
  String get bkTypeAutism;

  /// No description provided for @bkTypeAppetite.
  ///
  /// In fr, this message translates to:
  /// **'Perte d\'appétit et alimentation'**
  String get bkTypeAppetite;

  /// No description provided for @bkTypeMothersGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupes d\'écoute pour mamans épuisées'**
  String get bkTypeMothersGroup;

  /// No description provided for @bkAppointmentPlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu du rendez-vous'**
  String get bkAppointmentPlace;

  /// No description provided for @bkAvailableSlots.
  ///
  /// In fr, this message translates to:
  /// **'Créneaux disponibles'**
  String get bkAvailableSlots;

  /// No description provided for @bkNoSlotThatDay.
  ///
  /// In fr, this message translates to:
  /// **'Aucun créneau libre ce jour-là.'**
  String get bkNoSlotThatDay;

  /// No description provided for @bkReasonHint.
  ///
  /// In fr, this message translates to:
  /// **'Motif (ex. fièvre, suivi…)'**
  String get bkReasonHint;

  /// No description provided for @bkMessageForDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Message pour le médecin'**
  String get bkMessageForDoctor;

  /// No description provided for @bkPayButton.
  ///
  /// In fr, this message translates to:
  /// **'Payer {price} DH · {mode}'**
  String bkPayButton(int price, String mode);

  /// No description provided for @bkCancelRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande ?'**
  String get bkCancelRequestTitle;

  /// No description provided for @bkCancelRequestBody.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande de rendez-vous pour {name} du {date} ?'**
  String bkCancelRequestBody(String name, String date);

  /// No description provided for @bkNo.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get bkNo;

  /// No description provided for @bkYes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get bkYes;

  /// No description provided for @bkYesCancel.
  ///
  /// In fr, this message translates to:
  /// **'Oui, annuler'**
  String get bkYesCancel;

  /// No description provided for @bkDateAtTime.
  ///
  /// In fr, this message translates to:
  /// **'{date} à {time}'**
  String bkDateAtTime(String date, String time);

  /// No description provided for @bkAtTime.
  ///
  /// In fr, this message translates to:
  /// **'à {time}'**
  String bkAtTime(String time);

  /// No description provided for @bkStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get bkStatusPending;

  /// No description provided for @bkStatusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get bkStatusConfirmed;

  /// No description provided for @bkStatusDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get bkStatusDone;

  /// No description provided for @bkStatusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get bkStatusCancelled;

  /// No description provided for @bkModePrice.
  ///
  /// In fr, this message translates to:
  /// **'{mode} · {price} DH'**
  String bkModePrice(String mode, int price);

  /// No description provided for @bkReasonLine.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {reason}'**
  String bkReasonLine(String reason);

  /// No description provided for @bkCancelRequest.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get bkCancelRequest;

  /// No description provided for @bkMyAppointments.
  ///
  /// In fr, this message translates to:
  /// **'Mes rendez-vous'**
  String get bkMyAppointments;

  /// No description provided for @bkMyAppointmentsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Consultations à venir et passées'**
  String get bkMyAppointmentsSubtitle;

  /// No description provided for @bkNoAppointmentsBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucun rendez-vous pour le moment.\nPrenez rendez-vous avec votre médecin.'**
  String get bkNoAppointmentsBody;

  /// No description provided for @bkPendingRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes en attente'**
  String get bkPendingRequests;

  /// No description provided for @bkHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get bkHistory;

  /// No description provided for @bkTypeVaccine.
  ///
  /// In fr, this message translates to:
  /// **'Vaccin'**
  String get bkTypeVaccine;

  /// No description provided for @bkTypeMeasure.
  ///
  /// In fr, this message translates to:
  /// **'Mesure'**
  String get bkTypeMeasure;

  /// No description provided for @bkTypeCoaching.
  ///
  /// In fr, this message translates to:
  /// **'Coaching'**
  String get bkTypeCoaching;

  /// No description provided for @bkTypeOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get bkTypeOther;

  /// No description provided for @bkTypeConsultation.
  ///
  /// In fr, this message translates to:
  /// **'Consultation'**
  String get bkTypeConsultation;

  /// No description provided for @bkRequestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée.'**
  String get bkRequestSent;

  /// No description provided for @bkAppointmentConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous confirmé.'**
  String get bkAppointmentConfirmed;

  /// No description provided for @bkScheduleSaved.
  ///
  /// In fr, this message translates to:
  /// **'Planning enregistré.'**
  String get bkScheduleSaved;

  /// No description provided for @bkAppointmentCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous annulé.'**
  String get bkAppointmentCancelled;

  /// No description provided for @bkWorkshopEnrolledTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription confirmée'**
  String get bkWorkshopEnrolledTitle;

  /// No description provided for @bkWorkshopEnrolledMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue à l’atelier ! Vous serez prévenu dès que le médecin lancera la session.'**
  String get bkWorkshopEnrolledMessage;

  /// No description provided for @bkPaymentFailed.
  ///
  /// In fr, this message translates to:
  /// **'Paiement impossible : {error}'**
  String bkPaymentFailed(String error);

  /// No description provided for @bkJoinFailedCode.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre ({code} : {message})'**
  String bkJoinFailedCode(String code, String message);

  /// No description provided for @bkJoinFailedDetail.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre ({error})'**
  String bkJoinFailedDetail(String error);

  /// No description provided for @bkJoinFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre'**
  String get bkJoinFailed;

  /// No description provided for @bkNoLivesLeftTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plus de lives ce mois-ci'**
  String get bkNoLivesLeftTitle;

  /// No description provided for @bkClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get bkClose;

  /// No description provided for @bkSeeOffers.
  ///
  /// In fr, this message translates to:
  /// **'Voir les offres'**
  String get bkSeeOffers;

  /// No description provided for @bkCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get bkCancel;

  /// No description provided for @bkOpenFailed.
  ///
  /// In fr, this message translates to:
  /// **'Ouverture impossible : {error}'**
  String bkOpenFailed(String error);

  /// No description provided for @bkWaitingDoctorNoTime.
  ///
  /// In fr, this message translates to:
  /// **'En attente du médecin. Vous serez notifié dès qu’il lancera l’atelier.'**
  String get bkWaitingDoctorNoTime;

  /// No description provided for @bkWaitingDoctorAt.
  ///
  /// In fr, this message translates to:
  /// **'En attente du médecin. Début prévu {when} — notification à son arrivée.'**
  String bkWaitingDoctorAt(String when);

  /// No description provided for @bkDateTba.
  ///
  /// In fr, this message translates to:
  /// **'Date à annoncer'**
  String get bkDateTba;

  /// No description provided for @bkWorkshopsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Sessions en direct animées par votre médecin'**
  String get bkWorkshopsSubtitle;

  /// No description provided for @bkNoWorkshops.
  ///
  /// In fr, this message translates to:
  /// **'Aucun atelier annoncé pour le moment.'**
  String get bkNoWorkshops;

  /// No description provided for @bkHostedByDefault.
  ///
  /// In fr, this message translates to:
  /// **'Animé par Dr Imane El Makhloufi'**
  String get bkHostedByDefault;

  /// No description provided for @bkHostedBy.
  ///
  /// In fr, this message translates to:
  /// **'Animé par {name}'**
  String bkHostedBy(String name);

  /// No description provided for @bkHostedByDr.
  ///
  /// In fr, this message translates to:
  /// **'Animé par Dr {name}'**
  String bkHostedByDr(String name);

  /// No description provided for @bkWsEnded.
  ///
  /// In fr, this message translates to:
  /// **'TERMINÉ'**
  String get bkWsEnded;

  /// No description provided for @bkWsCreditUsed.
  ///
  /// In fr, this message translates to:
  /// **'1 LIVE UTILISÉ'**
  String get bkWsCreditUsed;

  /// No description provided for @bkWsIncluded.
  ///
  /// In fr, this message translates to:
  /// **'INCLUS · 1 LIVE'**
  String get bkWsIncluded;

  /// No description provided for @bkWsWaitingDoctor.
  ///
  /// In fr, this message translates to:
  /// **'EN ATTENTE DU MÉDECIN'**
  String get bkWsWaitingDoctor;

  /// No description provided for @bkPriceDh.
  ///
  /// In fr, this message translates to:
  /// **'{price} DH'**
  String bkPriceDh(String price);

  /// No description provided for @bkPriceIncluded.
  ///
  /// In fr, this message translates to:
  /// **'{price} DH · inclus dans ton abonnement'**
  String bkPriceIncluded(String price);

  /// No description provided for @bkDateLabel.
  ///
  /// In fr, this message translates to:
  /// **'DATE'**
  String get bkDateLabel;

  /// No description provided for @bkMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count} min'**
  String bkMinutes(int count);

  /// No description provided for @bkWorkshopStartsInfo.
  ///
  /// In fr, this message translates to:
  /// **'Le médecin lancera l’atelier {when}. Vous recevrez une notification sur votre téléphone dès qu’il sera en direct.'**
  String bkWorkshopStartsInfo(String when);

  /// No description provided for @bkWorkshopMaterials.
  ///
  /// In fr, this message translates to:
  /// **'Supports de l’atelier'**
  String get bkWorkshopMaterials;

  /// No description provided for @bkWorkshopEndedButton.
  ///
  /// In fr, this message translates to:
  /// **'Atelier terminé'**
  String get bkWorkshopEndedButton;

  /// No description provided for @bkEnrollPrice.
  ///
  /// In fr, this message translates to:
  /// **'S’inscrire · {price} DH'**
  String bkEnrollPrice(String price);

  /// No description provided for @bkWaitingDoctorButton.
  ///
  /// In fr, this message translates to:
  /// **'En attente du médecin'**
  String get bkWaitingDoctorButton;

  /// No description provided for @bkJoinWorkshop.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre l’atelier'**
  String get bkJoinWorkshop;

  /// No description provided for @bkWorkshopFallbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Atelier'**
  String get bkWorkshopFallbackTitle;

  /// No description provided for @bkDocumentFallbackTitle.
  ///
  /// In fr, this message translates to:
  /// **'Document'**
  String get bkDocumentFallbackTitle;

  /// No description provided for @bkWorkshopLinkUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Lien de l’atelier indisponible.'**
  String get bkWorkshopLinkUnavailable;

  /// No description provided for @bkStatusScheduled.
  ///
  /// In fr, this message translates to:
  /// **'PROGRAMMÉ'**
  String get bkStatusScheduled;

  /// No description provided for @bkStatusEnded.
  ///
  /// In fr, this message translates to:
  /// **'TERMINÉ'**
  String get bkStatusEnded;

  /// No description provided for @bkStatusCanceled.
  ///
  /// In fr, this message translates to:
  /// **'ANNULÉ'**
  String get bkStatusCanceled;

  /// No description provided for @bkStatusRinging.
  ///
  /// In fr, this message translates to:
  /// **'APPEL ENTRANT'**
  String get bkStatusRinging;

  /// No description provided for @bkLiveJustStarted.
  ///
  /// In fr, this message translates to:
  /// **'Un live vient de commencer !'**
  String get bkLiveJustStarted;

  /// No description provided for @bkVoteSaved.
  ///
  /// In fr, this message translates to:
  /// **'Vote enregistré. Merci !'**
  String get bkVoteSaved;

  /// No description provided for @bkLiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Live — {title}'**
  String bkLiveTitle(String title);

  /// No description provided for @bkSubscriptionRequired.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement requis'**
  String get bkSubscriptionRequired;

  /// No description provided for @bkLiveReservedFor.
  ///
  /// In fr, this message translates to:
  /// **'Ce live est réservé aux abonnés {plan}. Souscrivez pour y accéder.'**
  String bkLiveReservedFor(String plan);

  /// No description provided for @bkLivesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lives du Docteur'**
  String get bkLivesTitle;

  /// No description provided for @bkNoLiveAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun live disponible'**
  String get bkNoLiveAvailable;

  /// No description provided for @bkUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get bkUpcoming;

  /// No description provided for @bkLivePolls.
  ///
  /// In fr, this message translates to:
  /// **'Sondages du live'**
  String get bkLivePolls;

  /// No description provided for @bkPollClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get bkPollClosed;

  /// No description provided for @bkTapToVote.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une option pour voter.'**
  String get bkTapToVote;

  /// No description provided for @bkNoVotesYet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun vote pour le moment.'**
  String get bkNoVotesYet;

  /// No description provided for @bkVotesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String bkVotesCount(int count);

  /// No description provided for @bkDoctorName.
  ///
  /// In fr, this message translates to:
  /// **'Dr. {name}'**
  String bkDoctorName(String name);

  /// No description provided for @bkJoinLive.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre le live'**
  String get bkJoinLive;

  /// No description provided for @bkEnrollLive.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire au live'**
  String get bkEnrollLive;

  /// No description provided for @bkCallEnded.
  ///
  /// In fr, this message translates to:
  /// **'Cet appel est terminé.'**
  String get bkCallEnded;

  /// No description provided for @bkCallJoinFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre l\'appel'**
  String get bkCallJoinFailed;

  /// No description provided for @bkCallWithDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Appel — Dr. {name}'**
  String bkCallWithDoctor(String name);

  /// No description provided for @bkDoctorFallback.
  ///
  /// In fr, this message translates to:
  /// **'Médecin'**
  String get bkDoctorFallback;

  /// No description provided for @bkCallsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appels du Médecin'**
  String get bkCallsTitle;

  /// No description provided for @bkNoCalls.
  ///
  /// In fr, this message translates to:
  /// **'Aucun appel du médecin'**
  String get bkNoCalls;

  /// No description provided for @bkRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get bkRefresh;

  /// No description provided for @bkCallActive.
  ///
  /// In fr, this message translates to:
  /// **'EN COURS'**
  String get bkCallActive;

  /// No description provided for @bkPrivateVideoCall.
  ///
  /// In fr, this message translates to:
  /// **'Appel vidéo privé'**
  String get bkPrivateVideoCall;

  /// No description provided for @bkJoinCall.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre l\'appel'**
  String get bkJoinCall;

  /// No description provided for @bkIncomingCall.
  ///
  /// In fr, this message translates to:
  /// **'Appel entrant'**
  String get bkIncomingCall;

  /// No description provided for @bkVideoCall.
  ///
  /// In fr, this message translates to:
  /// **'Appel vidéo'**
  String get bkVideoCall;

  /// No description provided for @bkDecline.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get bkDecline;

  /// No description provided for @bkAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get bkAccept;

  /// No description provided for @bkPaymentUrlMissing.
  ///
  /// In fr, this message translates to:
  /// **'URL de paiement manquante'**
  String get bkPaymentUrlMissing;

  /// No description provided for @bkPaymentStarted.
  ///
  /// In fr, this message translates to:
  /// **'Paiement lancé — vérification automatique.'**
  String get bkPaymentStarted;

  /// No description provided for @bkSubscriptionActivatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement activé'**
  String get bkSubscriptionActivatedTitle;

  /// No description provided for @bkSubscriptionActivatedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Paiement accepté. Les lives et le contenu Premium sont débloqués pour votre famille.'**
  String get bkSubscriptionActivatedMessage;

  /// No description provided for @bkCancelSubscriptionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Résilier ?'**
  String get bkCancelSubscriptionTitle;

  /// No description provided for @bkCancelSubscriptionBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre abonnement restera actif jusqu\'à la fin de la période.'**
  String get bkCancelSubscriptionBody;

  /// No description provided for @bkFreePlan.
  ///
  /// In fr, this message translates to:
  /// **'Plan Gratuit'**
  String get bkFreePlan;

  /// No description provided for @bkPlansSection.
  ///
  /// In fr, this message translates to:
  /// **'Plans'**
  String get bkPlansSection;

  /// No description provided for @bkInvoicesSection.
  ///
  /// In fr, this message translates to:
  /// **'Factures'**
  String get bkInvoicesSection;

  /// No description provided for @bkUpgradeToFamily.
  ///
  /// In fr, this message translates to:
  /// **'Passez à Family pour débloquer tous les avantages.'**
  String get bkUpgradeToFamily;

  /// No description provided for @bkExpiresOn.
  ///
  /// In fr, this message translates to:
  /// **'Expire le {date}'**
  String bkExpiresOn(String date);

  /// No description provided for @bkActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get bkActive;

  /// No description provided for @bkCancelSubscription.
  ///
  /// In fr, this message translates to:
  /// **'Résilier'**
  String get bkCancelSubscription;

  /// No description provided for @bkLivesPerMonth.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 live par mois} other{{count} lives par mois}}'**
  String bkLivesPerMonth(int count);

  /// No description provided for @bkPriceMad.
  ///
  /// In fr, this message translates to:
  /// **'{price} MAD'**
  String bkPriceMad(String price);

  /// No description provided for @bkTierMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 mois} other{{count} mois}}'**
  String bkTierMonths(int count);

  /// No description provided for @bkTierYears.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 an} other{{count} ans}}'**
  String bkTierYears(int count);

  /// No description provided for @bkSubscriptionActive.
  ///
  /// In fr, this message translates to:
  /// **'Abonnement actif'**
  String get bkSubscriptionActive;

  /// No description provided for @bkSubscribe.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner'**
  String get bkSubscribe;

  /// No description provided for @bkInvoiceNumber.
  ///
  /// In fr, this message translates to:
  /// **'Facture #{id}'**
  String bkInvoiceNumber(String id);

  /// No description provided for @bkContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get bkContinue;

  /// No description provided for @bkSecurePayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement sécurisé'**
  String get bkSecurePayment;

  /// No description provided for @bkLivesRemaining.
  ///
  /// In fr, this message translates to:
  /// **'Lives restants · {plan}'**
  String bkLivesRemaining(String plan);

  /// No description provided for @bkCounterExhausted.
  ///
  /// In fr, this message translates to:
  /// **'Compteur épuisé ce mois-ci'**
  String get bkCounterExhausted;

  /// No description provided for @bkCreditsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'{remaining} sur {quota} disponibles'**
  String bkCreditsAvailable(int remaining, int quota);

  /// No description provided for @bkCreditsExhaustedHint.
  ///
  /// In fr, this message translates to:
  /// **'Inscris-toi individuellement aux ateliers ou attends la réinitialisation.'**
  String get bkCreditsExhaustedHint;

  /// No description provided for @bkCreditsRuleHint.
  ///
  /// In fr, this message translates to:
  /// **'1 live ou atelier = 1 crédit. Revenir sur le même live est gratuit.'**
  String get bkCreditsRuleHint;

  /// No description provided for @bkPlanFree.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit'**
  String get bkPlanFree;

  /// No description provided for @bkChatClosedByDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation est fermée par le médecin. Vous ne pouvez plus envoyer de message.'**
  String get bkChatClosedByDoctor;

  /// No description provided for @bkChatWasClosed.
  ///
  /// In fr, this message translates to:
  /// **'Cette conversation a été fermée par le médecin. Vous ne pouvez plus envoyer de message.'**
  String get bkChatWasClosed;

  /// No description provided for @bkSendFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'envoi. Veuillez réessayer.'**
  String get bkSendFailed;

  /// No description provided for @bkConversationClosed.
  ///
  /// In fr, this message translates to:
  /// **'Conversation fermée'**
  String get bkConversationClosed;

  /// No description provided for @bkYourDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Votre médecin'**
  String get bkYourDoctor;

  /// No description provided for @bkConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get bkConnected;

  /// No description provided for @bkOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get bkOffline;

  /// No description provided for @bkStartConversation.
  ///
  /// In fr, this message translates to:
  /// **'Commencez la conversation.'**
  String get bkStartConversation;

  /// No description provided for @bkChatClosedBanner.
  ///
  /// In fr, this message translates to:
  /// **'Conversation fermée par le médecin. Vous ne pouvez plus envoyer de message.'**
  String get bkChatClosedBanner;

  /// No description provided for @bkMessageHint.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre message…'**
  String get bkMessageHint;

  /// No description provided for @bkMessagingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messagerie'**
  String get bkMessagingTitle;

  /// No description provided for @bkRealtimeUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel indisponible — {error}. Appuyez pour réessayer.'**
  String bkRealtimeUnavailable(String error);

  /// No description provided for @bkNoConversations.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation'**
  String get bkNoConversations;

  /// No description provided for @bkNoConversationsBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre médecin ouvre la conversation quand un suivi le demande. Son premier message apparaîtra ici et vous serez prévenu.'**
  String get bkNoConversationsBody;

  /// No description provided for @bkConversationClosedShort.
  ///
  /// In fr, this message translates to:
  /// **'Fermée'**
  String get bkConversationClosedShort;

  /// No description provided for @drCallCreateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de créer l\'appel'**
  String get drCallCreateFailed;

  /// No description provided for @drCallTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appel — {name}'**
  String drCallTitle(String name);

  /// No description provided for @drVideoCallsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appels vidéo'**
  String get drVideoCallsTitle;

  /// No description provided for @drNoParentContacts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun parent dans vos contacts'**
  String get drNoParentContacts;

  /// No description provided for @drRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get drRefresh;

  /// No description provided for @drCallAction.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get drCallAction;

  /// No description provided for @drDoctorSpace.
  ///
  /// In fr, this message translates to:
  /// **'Espace Médecin'**
  String get drDoctorSpace;

  /// No description provided for @drConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get drConnected;

  /// No description provided for @drHelloComma.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour,'**
  String get drHelloComma;

  /// No description provided for @drLiveCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Live'**
  String get drLiveCardTitle;

  /// No description provided for @drLiveCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Lancer ou rejoindre un direct\nen vidéo avec vos patients.'**
  String get drLiveCardSubtitle;

  /// No description provided for @drCallCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Appel'**
  String get drCallCardTitle;

  /// No description provided for @drCallCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo-appel en direct avec\nun parent en 1 clic.'**
  String get drCallCardSubtitle;

  /// No description provided for @drMessagesCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Discutez en temps réel avec\nvos patients.'**
  String get drMessagesCardSubtitle;

  /// No description provided for @drAppointmentsCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Gérez les demandes de\nrendez-vous des parents.'**
  String get drAppointmentsCardSubtitle;

  /// No description provided for @drPlanningCardTitle.
  ///
  /// In fr, this message translates to:
  /// **'Planning'**
  String get drPlanningCardTitle;

  /// No description provided for @drPlanningCardSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Définissez vos jours et\nhoraires de consultation.'**
  String get drPlanningCardSubtitle;

  /// No description provided for @drLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement.'**
  String get drLoadError;

  /// No description provided for @drDateAtTime.
  ///
  /// In fr, this message translates to:
  /// **'{date} à {time}'**
  String drDateAtTime(String date, String time);

  /// No description provided for @drConfirmAppointmentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le rendez-vous'**
  String get drConfirmAppointmentTitle;

  /// No description provided for @drAdjustDateFor.
  ///
  /// In fr, this message translates to:
  /// **'Ajustez la date/heure si nécessaire pour {name}.'**
  String drAdjustDateFor(String name);

  /// No description provided for @drConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get drConfirm;

  /// No description provided for @drRefuseRequestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser la demande ?'**
  String get drRefuseRequestTitle;

  /// No description provided for @drReasonOptional.
  ///
  /// In fr, this message translates to:
  /// **'Motif (optionnel)'**
  String get drReasonOptional;

  /// No description provided for @drBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get drBack;

  /// No description provided for @drRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get drRefuse;

  /// No description provided for @drPlaceCabinet.
  ///
  /// In fr, this message translates to:
  /// **'AU CABINET · 400 DH'**
  String get drPlaceCabinet;

  /// No description provided for @drPlaceOnline.
  ///
  /// In fr, this message translates to:
  /// **'EN LIGNE · 500 DH'**
  String get drPlaceOnline;

  /// No description provided for @drPlaceCabinetHint.
  ///
  /// In fr, this message translates to:
  /// **'Le parent vient au cabinet'**
  String get drPlaceCabinetHint;

  /// No description provided for @drPlaceOnlineHint.
  ///
  /// In fr, this message translates to:
  /// **'Consultation vidéo à distance'**
  String get drPlaceOnlineHint;

  /// No description provided for @drOnSite.
  ///
  /// In fr, this message translates to:
  /// **'SUR PLACE'**
  String get drOnSite;

  /// No description provided for @drPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get drPending;

  /// No description provided for @drParentLabel.
  ///
  /// In fr, this message translates to:
  /// **'Parent : {name}'**
  String drParentLabel(String name);

  /// No description provided for @drReasonLabel.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {reason}'**
  String drReasonLabel(String reason);

  /// No description provided for @drPendingRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes en attente'**
  String get drPendingRequests;

  /// No description provided for @drUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get drUpcoming;

  /// No description provided for @drNoAppointmentRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande de rendez-vous\npour le moment.'**
  String get drNoAppointmentRequests;

  /// No description provided for @drDayMonday.
  ///
  /// In fr, this message translates to:
  /// **'Lundi'**
  String get drDayMonday;

  /// No description provided for @drDayTuesday.
  ///
  /// In fr, this message translates to:
  /// **'Mardi'**
  String get drDayTuesday;

  /// No description provided for @drDayWednesday.
  ///
  /// In fr, this message translates to:
  /// **'Mercredi'**
  String get drDayWednesday;

  /// No description provided for @drDayThursday.
  ///
  /// In fr, this message translates to:
  /// **'Jeudi'**
  String get drDayThursday;

  /// No description provided for @drDayFriday.
  ///
  /// In fr, this message translates to:
  /// **'Vendredi'**
  String get drDayFriday;

  /// No description provided for @drDaySaturday.
  ///
  /// In fr, this message translates to:
  /// **'Samedi'**
  String get drDaySaturday;

  /// No description provided for @drDaySunday.
  ///
  /// In fr, this message translates to:
  /// **'Dimanche'**
  String get drDaySunday;

  /// No description provided for @drHoursTitle.
  ///
  /// In fr, this message translates to:
  /// **'{day} — Horaires'**
  String drHoursTitle(String day);

  /// No description provided for @drLeaveDayEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Laissez le jour vide pour fermer.'**
  String get drLeaveDayEmpty;

  /// No description provided for @drStartAt.
  ///
  /// In fr, this message translates to:
  /// **'Début {time}'**
  String drStartAt(String time);

  /// No description provided for @drEndAt.
  ///
  /// In fr, this message translates to:
  /// **'Fin {time}'**
  String drEndAt(String time);

  /// No description provided for @drCloseDay.
  ///
  /// In fr, this message translates to:
  /// **'Fermer le jour'**
  String get drCloseDay;

  /// No description provided for @drSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get drSave;

  /// No description provided for @drSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur d\'enregistrement.'**
  String get drSaveError;

  /// No description provided for @drMySchedule.
  ///
  /// In fr, this message translates to:
  /// **'Mon planning'**
  String get drMySchedule;

  /// No description provided for @drSaving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get drSaving;

  /// No description provided for @drSaveSchedule.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le planning'**
  String get drSaveSchedule;

  /// No description provided for @drClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get drClosed;

  /// No description provided for @drCloseThisDay.
  ///
  /// In fr, this message translates to:
  /// **'Fermer ce jour'**
  String get drCloseThisDay;

  /// No description provided for @drEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get drEdit;

  /// No description provided for @drNewLive.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau live'**
  String get drNewLive;

  /// No description provided for @drLiveTitleField.
  ///
  /// In fr, this message translates to:
  /// **'Titre du live'**
  String get drLiveTitleField;

  /// No description provided for @drTitleRequired.
  ///
  /// In fr, this message translates to:
  /// **'Titre requis'**
  String get drTitleRequired;

  /// No description provided for @drThemeField.
  ///
  /// In fr, this message translates to:
  /// **'Thème (ex: Vaccins)'**
  String get drThemeField;

  /// No description provided for @drThemeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Thème requis'**
  String get drThemeRequired;

  /// No description provided for @drStartField.
  ///
  /// In fr, this message translates to:
  /// **'Début (AAAA-MM-JJ HH:MM:SS)'**
  String get drStartField;

  /// No description provided for @drDateRequired.
  ///
  /// In fr, this message translates to:
  /// **'Date requise'**
  String get drDateRequired;

  /// No description provided for @drDateAfterNow.
  ///
  /// In fr, this message translates to:
  /// **'Date après maintenant'**
  String get drDateAfterNow;

  /// No description provided for @drLiveAudience.
  ///
  /// In fr, this message translates to:
  /// **'Public du live'**
  String get drLiveAudience;

  /// No description provided for @drAllSubscribers.
  ///
  /// In fr, this message translates to:
  /// **'Tous les abonnés'**
  String get drAllSubscribers;

  /// No description provided for @drFamilyOnly.
  ///
  /// In fr, this message translates to:
  /// **'Family uniquement'**
  String get drFamilyOnly;

  /// No description provided for @drFamilyPlusOnly.
  ///
  /// In fr, this message translates to:
  /// **'Family Plus uniquement'**
  String get drFamilyPlusOnly;

  /// No description provided for @drCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get drCancel;

  /// No description provided for @drCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get drCreate;

  /// No description provided for @drLiveCreateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Création du live impossible'**
  String get drLiveCreateFailed;

  /// No description provided for @drLiveRoomTitle.
  ///
  /// In fr, this message translates to:
  /// **'Live — {title}'**
  String drLiveRoomTitle(String title);

  /// No description provided for @drEndLiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminer le live ?'**
  String get drEndLiveTitle;

  /// No description provided for @drYesEnd.
  ///
  /// In fr, this message translates to:
  /// **'Oui, terminer'**
  String get drYesEnd;

  /// No description provided for @drMyLives.
  ///
  /// In fr, this message translates to:
  /// **'Mes Lives'**
  String get drMyLives;

  /// No description provided for @drStartLive.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un live'**
  String get drStartLive;

  /// No description provided for @drNoLives.
  ///
  /// In fr, this message translates to:
  /// **'Aucun live pour le moment'**
  String get drNoLives;

  /// No description provided for @drStatusLive.
  ///
  /// In fr, this message translates to:
  /// **'EN DIRECT'**
  String get drStatusLive;

  /// No description provided for @drStatusScheduled.
  ///
  /// In fr, this message translates to:
  /// **'PROGRAMMÉ'**
  String get drStatusScheduled;

  /// No description provided for @drStatusEnded.
  ///
  /// In fr, this message translates to:
  /// **'TERMINÉ'**
  String get drStatusEnded;

  /// No description provided for @drStatusCanceled.
  ///
  /// In fr, this message translates to:
  /// **'ANNULÉ'**
  String get drStatusCanceled;

  /// No description provided for @drLaunch.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get drLaunch;

  /// No description provided for @drJoin.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get drJoin;

  /// No description provided for @drEndCallTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminer l\'appel ?'**
  String get drEndCallTitle;

  /// No description provided for @drEndCallBody.
  ///
  /// In fr, this message translates to:
  /// **'L\'appel sera terminé pour tous les participants.'**
  String get drEndCallBody;

  /// No description provided for @drEnd.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get drEnd;

  /// No description provided for @drNewPollFromDoctor.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau sondage du docteur : « {question} »'**
  String drNewPollFromDoctor(String question);

  /// No description provided for @drVoteSaved.
  ///
  /// In fr, this message translates to:
  /// **'Vote enregistré. Merci !'**
  String get drVoteSaved;

  /// No description provided for @drNewPoll.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau sondage'**
  String get drNewPoll;

  /// No description provided for @drPollQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Question du sondage'**
  String get drPollQuestion;

  /// No description provided for @drPollOption.
  ///
  /// In fr, this message translates to:
  /// **'Option {number}'**
  String drPollOption(int number);

  /// No description provided for @drAddOption.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une option'**
  String get drAddOption;

  /// No description provided for @drLaunchPoll.
  ///
  /// In fr, this message translates to:
  /// **'Lancer le sondage'**
  String get drLaunchPoll;

  /// No description provided for @drLivePolls.
  ///
  /// In fr, this message translates to:
  /// **'Sondages du live'**
  String get drLivePolls;

  /// No description provided for @drNewShort.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get drNewShort;

  /// No description provided for @drCollapsePolls.
  ///
  /// In fr, this message translates to:
  /// **'Réduire les sondages'**
  String get drCollapsePolls;

  /// No description provided for @drNoPolls.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sondage pour le moment.'**
  String get drNoPolls;

  /// No description provided for @drStartPoll.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un sondage'**
  String get drStartPoll;

  /// No description provided for @drClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get drClose;

  /// No description provided for @drDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get drDelete;

  /// No description provided for @drTapToVote.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une option pour voter.'**
  String get drTapToVote;

  /// No description provided for @drNoVotes.
  ///
  /// In fr, this message translates to:
  /// **'Aucun vote pour le moment.'**
  String get drNoVotes;

  /// No description provided for @drVotesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 vote} other{{count} votes}}'**
  String drVotesCount(int count);

  /// No description provided for @drShareMyScreen.
  ///
  /// In fr, this message translates to:
  /// **'Partager mon écran'**
  String get drShareMyScreen;

  /// No description provided for @drEndCall.
  ///
  /// In fr, this message translates to:
  /// **'Terminer l\'appel'**
  String get drEndCall;

  /// No description provided for @drLeave.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get drLeave;

  /// No description provided for @drRoomOpenFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la salle'**
  String get drRoomOpenFailed;

  /// No description provided for @drShareScreenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Partager ton écran'**
  String get drShareScreenTitle;

  /// No description provided for @drShareScreenBody.
  ///
  /// In fr, this message translates to:
  /// **'Pendant un live, seul le docteur peut partager son écran.\n\nLe partage n\'est pas possible depuis l\'application du téléphone : les navigateurs intégrés aux mobiles ne savent pas capturer l\'écran. Ouvre le live sur ton ordinateur, le bouton « Share screen » apparaît dans la salle et les parents voient ton écran dans l\'app.'**
  String get drShareScreenBody;

  /// No description provided for @drAddressCopied.
  ///
  /// In fr, this message translates to:
  /// **'Adresse copiée — ouvre-la sur ton ordinateur.'**
  String get drAddressCopied;

  /// No description provided for @drCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get drCopy;

  /// No description provided for @drParentsCantSeeButton.
  ///
  /// In fr, this message translates to:
  /// **'Les parents ne voient pas ce bouton : ils ne peuvent que regarder.'**
  String get drParentsCantSeeButton;

  /// No description provided for @drUnderstood.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get drUnderstood;

  /// No description provided for @drMyProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get drMyProfile;

  /// No description provided for @drDownloadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement impossible'**
  String get drDownloadFailed;

  /// No description provided for @drServerTooSlow.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre.'**
  String get drServerTooSlow;

  /// No description provided for @drUnexpectedError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur inattendue ({error})'**
  String drUnexpectedError(String error);

  /// No description provided for @drGenericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get drGenericError;

  /// No description provided for @drServerUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur.'**
  String get drServerUnreachable;

  /// No description provided for @drEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Email requis'**
  String get drEmailRequired;

  /// No description provided for @drEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get drEmailInvalid;

  /// No description provided for @drPasswordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe requis'**
  String get drPasswordRequired;

  /// No description provided for @drMinChars.
  ///
  /// In fr, this message translates to:
  /// **'{min, plural, other{Minimum {min} caractères}}'**
  String drMinChars(int min);

  /// No description provided for @drThisFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ requis'**
  String get drThisFieldRequired;

  /// No description provided for @drFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'{label} requis'**
  String drFieldRequired(String label);

  /// No description provided for @drInvalidValue.
  ///
  /// In fr, this message translates to:
  /// **'Valeur invalide'**
  String get drInvalidValue;

  /// No description provided for @drMustBePositive.
  ///
  /// In fr, this message translates to:
  /// **'Doit être positif'**
  String get drMustBePositive;

  /// No description provided for @drCamMicRequired.
  ///
  /// In fr, this message translates to:
  /// **'Caméra et micro requis'**
  String get drCamMicRequired;

  /// No description provided for @drCamMicBody.
  ///
  /// In fr, this message translates to:
  /// **'Pour passer ou recevoir un appel vidéo, autorisez la caméra et le microphone dans les réglages de votre téléphone.'**
  String get drCamMicBody;

  /// No description provided for @drLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get drLater;

  /// No description provided for @drOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get drOpenSettings;

  /// No description provided for @drEmptyFile.
  ///
  /// In fr, this message translates to:
  /// **'Fichier vide reçu.'**
  String get drEmptyFile;

  /// No description provided for @drCannotOpenFile.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir le fichier.'**
  String get drCannotOpenFile;

  /// No description provided for @drNoAppToOpen.
  ///
  /// In fr, this message translates to:
  /// **'Aucune application disponible pour ouvrir ce fichier.'**
  String get drNoAppToOpen;

  /// No description provided for @acceptLegalPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les '**
  String get acceptLegalPrefix;

  /// No description provided for @acceptLegalAnd.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get acceptLegalAnd;

  /// No description provided for @termsOfUseLink.
  ///
  /// In fr, this message translates to:
  /// **'Conditions générales d\'utilisation'**
  String get termsOfUseLink;

  /// No description provided for @permTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisations'**
  String get permTitle;

  /// No description provided for @permNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get permNotifications;

  /// No description provided for @permNotificationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Rappels de rendez-vous, vaccins et messages'**
  String get permNotificationsHint;

  /// No description provided for @permCamera.
  ///
  /// In fr, this message translates to:
  /// **'Caméra'**
  String get permCamera;

  /// No description provided for @permCameraHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour les appels vidéo et les lives'**
  String get permCameraHint;

  /// No description provided for @permMicrophone.
  ///
  /// In fr, this message translates to:
  /// **'Micro'**
  String get permMicrophone;

  /// No description provided for @permMicrophoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Pour qu\'on vous entende pendant les appels et les lives'**
  String get permMicrophoneHint;

  /// No description provided for @permSettingsNote.
  ///
  /// In fr, this message translates to:
  /// **'Pour retirer une autorisation, les réglages de votre téléphone s\'ouvrent.'**
  String get permSettingsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
