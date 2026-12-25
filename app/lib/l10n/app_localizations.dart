import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'SANTÉ+ FASO'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Accompagnement quotidien des patients chroniques'**
  String get appSubtitle;

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get navToday;

  /// No description provided for @navMedications.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments'**
  String get navMedications;

  /// No description provided for @navHealthLog.
  ///
  /// In fr, this message translates to:
  /// **'Carnet'**
  String get navHealthLog;

  /// No description provided for @navMap.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get navMap;

  /// No description provided for @navMore.
  ///
  /// In fr, this message translates to:
  /// **'Mon espace'**
  String get navMore;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer pour le moment'**
  String get commonSkip;

  /// No description provided for @commonLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement en cours…'**
  String get commonLoading;

  /// No description provided for @commonOfflineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get commonOfflineTitle;

  /// No description provided for @commonOfflineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet. Vos rappels et votre carnet continuent de fonctionner normalement.'**
  String get commonOfflineMessage;

  /// No description provided for @commonPermissionDeniedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation refusée'**
  String get commonPermissionDeniedTitle;

  /// No description provided for @commonOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les paramètres'**
  String get commonOpenSettings;

  /// No description provided for @commonErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Veuillez réessayer.'**
  String get commonErrorGeneric;

  /// No description provided for @medicalDisclaimerShort.
  ///
  /// In fr, this message translates to:
  /// **'Information générale : ne remplace pas un avis médical. Consultez un médecin, un pharmacien ou un CSPS.'**
  String get medicalDisclaimerShort;

  /// No description provided for @medicalDisclaimerFull.
  ///
  /// In fr, this message translates to:
  /// **'SANTÉ+ FASO explique et rappelle vos traitements. L\'application ne pose aucun diagnostic, ne prescrit rien et ne modifie jamais une posologie. En cas de doute, d\'effet indésirable ou d\'urgence, consultez immédiatement un médecin, un pharmacien ou le centre de santé (CSPS) le plus proche.'**
  String get medicalDisclaimerFull;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur SANTÉ+ FASO'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In fr, this message translates to:
  /// **'Un endroit calme et sûr pour prendre soin de vous et de ceux que vous aimez.'**
  String get onboardingWelcomeBody;

  /// No description provided for @introNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get introStart;

  /// No description provided for @introSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get introSkip;

  /// No description provided for @introRemindersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos prises, à l\'heure'**
  String get introRemindersTitle;

  /// No description provided for @introRemindersBody.
  ///
  /// In fr, this message translates to:
  /// **'Un rappel discret, même sans internet. Aucun nom de médicament ne s\'affiche sur l\'écran verrouillé.'**
  String get introRemindersBody;

  /// No description provided for @introLogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Un carnet pour le médecin'**
  String get introLogTitle;

  /// No description provided for @introLogBody.
  ///
  /// In fr, this message translates to:
  /// **'Notez tension, glycémie et symptômes. Montrez-les en un geste à la consultation.'**
  String get introLogBody;

  /// No description provided for @introPrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos données, à l\'abri'**
  String get introPrivacyTitle;

  /// No description provided for @introPrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos données restent chiffrées sur votre téléphone, protégées par votre code. Aucun compte n\'est obligatoire.'**
  String get introPrivacyBody;

  /// No description provided for @onboardingLegalTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité médicale et confidentialité'**
  String get onboardingLegalTitle;

  /// No description provided for @onboardingLegalAcceptLabel.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai lu et compris que SANTÉ+ FASO ne remplace pas un médecin et ne modifie jamais ma posologie.'**
  String get onboardingLegalAcceptLabel;

  /// No description provided for @onboardingPinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer votre code PIN'**
  String get onboardingPinTitle;

  /// No description provided for @onboardingPinSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un code de 4 à 6 chiffres pour protéger vos données de santé sur ce téléphone.'**
  String get onboardingPinSubtitle;

  /// No description provided for @onboardingPinWarning.
  ///
  /// In fr, this message translates to:
  /// **'Important : aucune porte dérobée n\'existe. Si vous oubliez votre code PIN et que la biométrie échoue, l\'unique solution sera de réinitialiser et supprimer toutes les données locales.'**
  String get onboardingPinWarning;

  /// No description provided for @onboardingPinLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN (4 à 6 chiffres)'**
  String get onboardingPinLabel;

  /// No description provided for @onboardingPinConfirmLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le code PIN'**
  String get onboardingPinConfirmLabel;

  /// No description provided for @onboardingPinMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les deux codes PIN ne correspondent pas.'**
  String get onboardingPinMismatch;

  /// No description provided for @onboardingPinInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entrez entre 4 et 6 chiffres uniquement.'**
  String get onboardingPinInvalid;

  /// No description provided for @onboardingBiometricTitle.
  ///
  /// In fr, this message translates to:
  /// **'Déverrouillage par biométrie'**
  String get onboardingBiometricTitle;

  /// No description provided for @onboardingBiometricSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Activez votre empreinte digitale ou reconnaissance faciale pour ouvrir l\'application plus vite. Votre code PIN reste toujours disponible en secours.'**
  String get onboardingBiometricSubtitle;

  /// No description provided for @onboardingBiometricEnable.
  ///
  /// In fr, this message translates to:
  /// **'Activer la biométrie'**
  String get onboardingBiometricEnable;

  /// No description provided for @onboardingBiometricUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'La biométrie n\'est pas configurée sur cet appareil. Vous utiliserez votre code PIN.'**
  String get onboardingBiometricUnavailable;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil patient'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations restent stockées localement et chiffrées sur votre téléphone.'**
  String get onboardingProfileSubtitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom ou prénom'**
  String get profileNameLabel;

  /// No description provided for @profileNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez indiquer votre nom.'**
  String get profileNameRequired;

  /// No description provided for @profileBirthYearLabel.
  ///
  /// In fr, this message translates to:
  /// **'Année de naissance (facultatif)'**
  String get profileBirthYearLabel;

  /// No description provided for @profileBirthYearInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Année invalide (entre 1900 et l\'année en cours).'**
  String get profileBirthYearInvalid;

  /// No description provided for @profileConditionsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Maladies suivies'**
  String get profileConditionsLabel;

  /// No description provided for @conditionDiabetes.
  ///
  /// In fr, this message translates to:
  /// **'Diabète'**
  String get conditionDiabetes;

  /// No description provided for @conditionHypertension.
  ///
  /// In fr, this message translates to:
  /// **'Hypertension'**
  String get conditionHypertension;

  /// No description provided for @conditionSickleCell.
  ///
  /// In fr, this message translates to:
  /// **'Drépanocytose'**
  String get conditionSickleCell;

  /// No description provided for @conditionRecurrentMalaria.
  ///
  /// In fr, this message translates to:
  /// **'Paludisme récurrent'**
  String get conditionRecurrentMalaria;

  /// No description provided for @conditionOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get conditionOther;

  /// No description provided for @profileEmergencyNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Contact d\'urgence — Nom (facultatif)'**
  String get profileEmergencyNameLabel;

  /// No description provided for @profileEmergencyPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Contact d\'urgence — Téléphone (facultatif)'**
  String get profileEmergencyPhoneLabel;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser les rappels'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingNotificationsBody.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous rappeler vos prises à l\'heure exacte, SANTÉ+ FASO a besoin d\'afficher des notifications. Sur l\'écran verrouillé, le nom de vos médicaments n\'est jamais affiché.'**
  String get onboardingNotificationsBody;

  /// No description provided for @onboardingNotificationsGrant.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser les rappels'**
  String get onboardingNotificationsGrant;

  /// No description provided for @onboardingNotificationsGranted.
  ///
  /// In fr, this message translates to:
  /// **'Notifications autorisées.'**
  String get onboardingNotificationsGranted;

  /// No description provided for @onboardingNotificationsDenied.
  ///
  /// In fr, this message translates to:
  /// **'Notifications non autorisées. Vous pourrez les activer plus tard dans les paramètres.'**
  String get onboardingNotificationsDenied;

  /// No description provided for @lockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour chez vous'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre code PIN ou utilisez votre biométrie.'**
  String get lockSubtitle;

  /// No description provided for @lockUseBiometrics.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser la biométrie'**
  String get lockUseBiometrics;

  /// No description provided for @lockWrongPin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN incorrect.'**
  String get lockWrongPin;

  /// No description provided for @lockCooldownMessage.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais. Réessayez dans {seconds} s.'**
  String lockCooldownMessage(int seconds);

  /// No description provided for @lockForgotPin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN oublié ?'**
  String get lockForgotPin;

  /// No description provided for @lockResetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser toutes les données locales ?'**
  String get lockResetTitle;

  /// No description provided for @lockResetBody1.
  ///
  /// In fr, this message translates to:
  /// **'Par sécurité, votre code PIN ne peut pas être récupéré. Réinitialiser supprimera définitivement votre profil, vos médicaments, vos rappels, votre carnet et vos ordonnances sur ce téléphone.'**
  String get lockResetBody1;

  /// No description provided for @lockResetBody2.
  ///
  /// In fr, this message translates to:
  /// **'Dernière confirmation : cette action est irréversible. Voulez-vous vraiment tout effacer ?'**
  String get lockResetBody2;

  /// No description provided for @lockResetConfirmAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer et recommencer'**
  String get lockResetConfirmAction;

  /// No description provided for @todayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get todayTitle;

  /// No description provided for @todayScanButton.
  ///
  /// In fr, this message translates to:
  /// **'Scanner une ordonnance'**
  String get todayScanButton;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune prise prévue aujourd\'hui'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un médicament dans l\'onglet Médicaments ou scannez une ordonnance.'**
  String get todayEmptySubtitle;

  /// No description provided for @todayReminderBlockedBanner.
  ///
  /// In fr, this message translates to:
  /// **'Les rappels sont bloqués ou restreints sur ce téléphone. Activez-les pour ne manquer aucune prise.'**
  String get todayReminderBlockedBanner;

  /// No description provided for @intakeStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'À prendre'**
  String get intakeStatusPending;

  /// No description provided for @intakeStatusTaken.
  ///
  /// In fr, this message translates to:
  /// **'Pris'**
  String get intakeStatusTaken;

  /// No description provided for @intakeStatusSnoozed.
  ///
  /// In fr, this message translates to:
  /// **'Reporté'**
  String get intakeStatusSnoozed;

  /// No description provided for @intakeStatusMissed.
  ///
  /// In fr, this message translates to:
  /// **'Oublié'**
  String get intakeStatusMissed;

  /// No description provided for @intakeStatusSkipped.
  ///
  /// In fr, this message translates to:
  /// **'Non pris'**
  String get intakeStatusSkipped;

  /// No description provided for @intakeActionTaken.
  ///
  /// In fr, this message translates to:
  /// **'Pris'**
  String get intakeActionTaken;

  /// No description provided for @intakeActionSnooze.
  ///
  /// In fr, this message translates to:
  /// **'Reporter'**
  String get intakeActionSnooze;

  /// No description provided for @intakeActionSkipped.
  ///
  /// In fr, this message translates to:
  /// **'Non pris'**
  String get intakeActionSkipped;

  /// No description provided for @intakeMissedAdvice.
  ///
  /// In fr, this message translates to:
  /// **'Prise marquée oubliée. Ne doublez jamais la dose suivante sans l\'avis d\'un médecin ou d\'un pharmacien.'**
  String get intakeMissedAdvice;

  /// No description provided for @medsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Médicaments'**
  String get medsTitle;

  /// No description provided for @medsAddButton.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un médicament'**
  String get medsAddButton;

  /// No description provided for @medsBatteryGuideButton.
  ///
  /// In fr, this message translates to:
  /// **'Aide batterie'**
  String get medsBatteryGuideButton;

  /// No description provided for @medsTestNotifButton.
  ///
  /// In fr, this message translates to:
  /// **'Notification test'**
  String get medsTestNotifButton;

  /// No description provided for @healthLogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carnet de suivi'**
  String get healthLogTitle;

  /// No description provided for @mapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Centres de santé et pharmacies'**
  String get mapTitle;

  /// No description provided for @moreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get moreTitle;

  /// No description provided for @moreProfileSection.
  ///
  /// In fr, this message translates to:
  /// **'Profil patient'**
  String get moreProfileSection;

  /// No description provided for @moreAccountSection.
  ///
  /// In fr, this message translates to:
  /// **'Compte (scan IA)'**
  String get moreAccountSection;

  /// No description provided for @moreConsentsSection.
  ///
  /// In fr, this message translates to:
  /// **'Consentements'**
  String get moreConsentsSection;

  /// No description provided for @morePreferencesSection.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get morePreferencesSection;

  /// No description provided for @moreMedicalInfoSection.
  ///
  /// In fr, this message translates to:
  /// **'Ressources médicales officielles'**
  String get moreMedicalInfoSection;

  /// No description provided for @moreDataSection.
  ///
  /// In fr, this message translates to:
  /// **'Mes données'**
  String get moreDataSection;

  /// No description provided for @moreLegalSection.
  ///
  /// In fr, this message translates to:
  /// **'Mentions légales et sécurité'**
  String get moreLegalSection;

  /// No description provided for @moreGlucoseUnit.
  ///
  /// In fr, this message translates to:
  /// **'Unité de glycémie'**
  String get moreGlucoseUnit;

  /// No description provided for @moreTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get moreTheme;

  /// No description provided for @moreAutoLock.
  ///
  /// In fr, this message translates to:
  /// **'Verrouillage automatique'**
  String get moreAutoLock;

  /// No description provided for @moreMissedDelay.
  ///
  /// In fr, this message translates to:
  /// **'Délai avant « Oublié »'**
  String get moreMissedDelay;

  /// No description provided for @moreExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF'**
  String get moreExportPdf;

  /// No description provided for @moreExportJson.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en JSON'**
  String get moreExportJson;

  /// No description provided for @moreWipeAll.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer toutes mes données'**
  String get moreWipeAll;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique (système)'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @autoLockImmediate.
  ///
  /// In fr, this message translates to:
  /// **'Immédiat'**
  String get autoLockImmediate;

  /// No description provided for @autoLock1Min.
  ///
  /// In fr, this message translates to:
  /// **'Après 1 minute'**
  String get autoLock1Min;

  /// No description provided for @autoLock5Min.
  ///
  /// In fr, this message translates to:
  /// **'Après 5 minutes'**
  String get autoLock5Min;

  /// No description provided for @autoLockManual.
  ///
  /// In fr, this message translates to:
  /// **'Manuel uniquement'**
  String get autoLockManual;

  /// No description provided for @glucoseUnitGL.
  ///
  /// In fr, this message translates to:
  /// **'g/L (par défaut)'**
  String get glucoseUnitGL;

  /// No description provided for @glucoseUnitMgDl.
  ///
  /// In fr, this message translates to:
  /// **'mg/dL'**
  String get glucoseUnitMgDl;

  /// No description provided for @glucoseUnitMmolL.
  ///
  /// In fr, this message translates to:
  /// **'mmol/L'**
  String get glucoseUnitMmolL;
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
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
