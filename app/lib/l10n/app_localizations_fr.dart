// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'SANTÉ+ FASO';

  @override
  String get appSubtitle => 'Accompagnement quotidien des patients chroniques';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navMedications => 'Médicaments';

  @override
  String get navHealthLog => 'Carnet';

  @override
  String get navMap => 'Carte';

  @override
  String get navMore => 'Mon espace';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonConfirm => 'Confirmer';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonSkip => 'Passer pour le moment';

  @override
  String get commonLoading => 'Chargement en cours…';

  @override
  String get commonOfflineTitle => 'Hors ligne';

  @override
  String get commonOfflineMessage =>
      'Pas de connexion internet. Vos rappels et votre carnet continuent de fonctionner normalement.';

  @override
  String get commonPermissionDeniedTitle => 'Autorisation refusée';

  @override
  String get commonOpenSettings => 'Ouvrir les paramètres';

  @override
  String get commonErrorGeneric =>
      'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get medicalDisclaimerShort =>
      'Information générale : ne remplace pas un avis médical. Consultez un médecin, un pharmacien ou un CSPS.';

  @override
  String get medicalDisclaimerFull =>
      'SANTÉ+ FASO explique et rappelle vos traitements. L\'application ne pose aucun diagnostic, ne prescrit rien et ne modifie jamais une posologie. En cas de doute, d\'effet indésirable ou d\'urgence, consultez immédiatement un médecin, un pharmacien ou le centre de santé (CSPS) le plus proche.';

  @override
  String get onboardingWelcomeTitle => 'Bienvenue sur SANTÉ+ FASO';

  @override
  String get onboardingWelcomeBody =>
      'Un endroit calme et sûr pour prendre soin de vous et de ceux que vous aimez.';

  @override
  String get introNext => 'Suivant';

  @override
  String get introStart => 'Commencer';

  @override
  String get introSkip => 'Passer';

  @override
  String get introRemindersTitle => 'Vos prises, à l\'heure';

  @override
  String get introRemindersBody =>
      'Un rappel discret, même sans internet. Aucun nom de médicament ne s\'affiche sur l\'écran verrouillé.';

  @override
  String get introLogTitle => 'Un carnet pour le médecin';

  @override
  String get introLogBody =>
      'Notez tension, glycémie et symptômes. Montrez-les en un geste à la consultation.';

  @override
  String get introPrivacyTitle => 'Vos données, à l\'abri';

  @override
  String get introPrivacyBody =>
      'Vos données restent chiffrées sur votre téléphone, protégées par votre code. Aucun compte n\'est obligatoire.';

  @override
  String get onboardingLegalTitle => 'Sécurité médicale et confidentialité';

  @override
  String get onboardingLegalAcceptLabel =>
      'J\'ai lu et compris que SANTÉ+ FASO ne remplace pas un médecin et ne modifie jamais ma posologie.';

  @override
  String get onboardingPinTitle => 'Créer votre code PIN';

  @override
  String get onboardingPinSubtitle =>
      'Choisissez un code de 4 à 6 chiffres pour protéger vos données de santé sur ce téléphone.';

  @override
  String get onboardingPinWarning =>
      'Important : aucune porte dérobée n\'existe. Si vous oubliez votre code PIN et que la biométrie échoue, l\'unique solution sera de réinitialiser et supprimer toutes les données locales.';

  @override
  String get onboardingPinLabel => 'Code PIN (4 à 6 chiffres)';

  @override
  String get onboardingPinConfirmLabel => 'Confirmer le code PIN';

  @override
  String get onboardingPinMismatch =>
      'Les deux codes PIN ne correspondent pas.';

  @override
  String get onboardingPinInvalid => 'Entrez entre 4 et 6 chiffres uniquement.';

  @override
  String get onboardingBiometricTitle => 'Déverrouillage par biométrie';

  @override
  String get onboardingBiometricSubtitle =>
      'Activez votre empreinte digitale ou reconnaissance faciale pour ouvrir l\'application plus vite. Votre code PIN reste toujours disponible en secours.';

  @override
  String get onboardingBiometricEnable => 'Activer la biométrie';

  @override
  String get onboardingBiometricUnavailable =>
      'La biométrie n\'est pas configurée sur cet appareil. Vous utiliserez votre code PIN.';

  @override
  String get onboardingProfileTitle => 'Votre profil patient';

  @override
  String get onboardingProfileSubtitle =>
      'Ces informations restent stockées localement et chiffrées sur votre téléphone.';

  @override
  String get profileNameLabel => 'Nom ou prénom';

  @override
  String get profileNameRequired => 'Veuillez indiquer votre nom.';

  @override
  String get profileBirthYearLabel => 'Année de naissance (facultatif)';

  @override
  String get profileBirthYearInvalid =>
      'Année invalide (entre 1900 et l\'année en cours).';

  @override
  String get profileConditionsLabel => 'Maladies suivies';

  @override
  String get conditionDiabetes => 'Diabète';

  @override
  String get conditionHypertension => 'Hypertension';

  @override
  String get conditionSickleCell => 'Drépanocytose';

  @override
  String get conditionRecurrentMalaria => 'Paludisme récurrent';

  @override
  String get conditionOther => 'Autre';

  @override
  String get profileEmergencyNameLabel =>
      'Contact d\'urgence — Nom (facultatif)';

  @override
  String get profileEmergencyPhoneLabel =>
      'Contact d\'urgence — Téléphone (facultatif)';

  @override
  String get onboardingNotificationsTitle => 'Autoriser les rappels';

  @override
  String get onboardingNotificationsBody =>
      'Pour vous rappeler vos prises à l\'heure exacte, SANTÉ+ FASO a besoin d\'afficher des notifications. Sur l\'écran verrouillé, le nom de vos médicaments n\'est jamais affiché.';

  @override
  String get onboardingNotificationsGrant => 'Autoriser les rappels';

  @override
  String get onboardingNotificationsGranted => 'Notifications autorisées.';

  @override
  String get onboardingNotificationsDenied =>
      'Notifications non autorisées. Vous pourrez les activer plus tard dans les paramètres.';

  @override
  String get lockTitle => 'Bon retour chez vous';

  @override
  String get lockSubtitle =>
      'Entrez votre code PIN ou utilisez votre biométrie.';

  @override
  String get lockUseBiometrics => 'Utiliser la biométrie';

  @override
  String get lockWrongPin => 'Code PIN incorrect.';

  @override
  String lockCooldownMessage(int seconds) {
    return 'Trop d\'essais. Réessayez dans $seconds s.';
  }

  @override
  String get lockForgotPin => 'Code PIN oublié ?';

  @override
  String get lockResetTitle => 'Réinitialiser toutes les données locales ?';

  @override
  String get lockResetBody1 =>
      'Par sécurité, votre code PIN ne peut pas être récupéré. Réinitialiser supprimera définitivement votre profil, vos médicaments, vos rappels, votre carnet et vos ordonnances sur ce téléphone.';

  @override
  String get lockResetBody2 =>
      'Dernière confirmation : cette action est irréversible. Voulez-vous vraiment tout effacer ?';

  @override
  String get lockResetConfirmAction => 'Tout effacer et recommencer';

  @override
  String get todayTitle => 'Aujourd\'hui';

  @override
  String get todayScanButton => 'Scanner une ordonnance';

  @override
  String get todayEmptyTitle => 'Aucune prise prévue aujourd\'hui';

  @override
  String get todayEmptySubtitle =>
      'Ajoutez un médicament dans l\'onglet Médicaments ou scannez une ordonnance.';

  @override
  String get todayReminderBlockedBanner =>
      'Les rappels sont bloqués ou restreints sur ce téléphone. Activez-les pour ne manquer aucune prise.';

  @override
  String get intakeStatusPending => 'À prendre';

  @override
  String get intakeStatusTaken => 'Pris';

  @override
  String get intakeStatusSnoozed => 'Reporté';

  @override
  String get intakeStatusMissed => 'Oublié';

  @override
  String get intakeStatusSkipped => 'Non pris';

  @override
  String get intakeActionTaken => 'Pris';

  @override
  String get intakeActionSnooze => 'Reporter';

  @override
  String get intakeActionSkipped => 'Non pris';

  @override
  String get intakeMissedAdvice =>
      'Prise marquée oubliée. Ne doublez jamais la dose suivante sans l\'avis d\'un médecin ou d\'un pharmacien.';

  @override
  String get medsTitle => 'Médicaments';

  @override
  String get medsAddButton => 'Ajouter un médicament';

  @override
  String get medsBatteryGuideButton => 'Aide batterie';

  @override
  String get medsTestNotifButton => 'Notification test';

  @override
  String get healthLogTitle => 'Carnet de suivi';

  @override
  String get mapTitle => 'Centres de santé et pharmacies';

  @override
  String get moreTitle => 'Plus';

  @override
  String get moreProfileSection => 'Profil patient';

  @override
  String get moreAccountSection => 'Compte (scan IA)';

  @override
  String get moreConsentsSection => 'Consentements';

  @override
  String get morePreferencesSection => 'Préférences';

  @override
  String get moreMedicalInfoSection => 'Ressources médicales officielles';

  @override
  String get moreDataSection => 'Mes données';

  @override
  String get moreLegalSection => 'Mentions légales et sécurité';

  @override
  String get moreGlucoseUnit => 'Unité de glycémie';

  @override
  String get moreTheme => 'Thème';

  @override
  String get moreAutoLock => 'Verrouillage automatique';

  @override
  String get moreMissedDelay => 'Délai avant « Oublié »';

  @override
  String get moreExportPdf => 'Exporter en PDF';

  @override
  String get moreExportJson => 'Exporter en JSON';

  @override
  String get moreWipeAll => 'Supprimer toutes mes données';

  @override
  String get themeSystem => 'Automatique (système)';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get autoLockImmediate => 'Immédiat';

  @override
  String get autoLock1Min => 'Après 1 minute';

  @override
  String get autoLock5Min => 'Après 5 minutes';

  @override
  String get autoLockManual => 'Manuel uniquement';

  @override
  String get glucoseUnitGL => 'g/L (par défaut)';

  @override
  String get glucoseUnitMgDl => 'mg/dL';

  @override
  String get glucoseUnitMmolL => 'mmol/L';
}
