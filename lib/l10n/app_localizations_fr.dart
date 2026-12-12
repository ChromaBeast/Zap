// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Profil';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get historyTitle => 'Historique';

  @override
  String get friendsTitle => 'Amis';

  @override
  String get receiveTitle => 'Recevoir';

  @override
  String get sendTitle => 'Envoyer';

  @override
  String get themeTitle => 'Thème';

  @override
  String get languageTitle => 'Langue';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get trayOpenZap => 'Ouvrir Zap';

  @override
  String get trayStatusTransferring => 'Zap — Transfert en cours';

  @override
  String get trayStatusReady => 'Zap — Prêt à recevoir';

  @override
  String get trayCloseMessage =>
      'Zap est toujours actif dans la zone de notification. Utilisez le menu de l’icône pour quitter.';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingFinish => 'Commencer';

  @override
  String get onboardingSetupChecklist => 'Lancer la liste de configuration';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Découvrez les appareils';

  @override
  String get onboardingDiscoverDescription =>
      'Les appareils à proximité apparaissent instantanément. Pas d’association, pas de mot de passe : touchez et c’est parti.';

  @override
  String get onboardingSelectTitle => 'Choisissez vos fichiers';

  @override
  String get onboardingSelectDescription =>
      'Photos, vidéos, documents. Rassemblez-les et envoyez le tout en une seule fois.';

  @override
  String get onboardingTransferTitle => 'Transfert instantané';

  @override
  String get onboardingTransferDescription =>
      'Regardez vos fichiers traverser la pièce en temps réel. Pas de cloud, pas d’attente.';

  @override
  String get onboardingVerifyTitle => 'Toujours vérifié';

  @override
  String get onboardingVerifyDescription =>
      'Chaque transfert est vérifié de bout en bout : les fichiers arrivent exactement tels qu’ils ont été envoyés.';

  @override
  String get qrMyCodeTitle => 'Mon QR code';

  @override
  String get qrSetupNotReadyTitle =>
      'La configuration QR n’est pas encore prête';

  @override
  String get qrSetupNotReadyMessage =>
      'Attendez la fin de l’enregistrement de l’appareil, puis rouvrez cet écran.';

  @override
  String get qrScanToConnect => 'Scanner pour se connecter';

  @override
  String get qrConnectionCode => 'Code de connexion';

  @override
  String get qrCopyConnectionCode => 'Copier le code';

  @override
  String get qrConnectionCodeCopied => 'Code de connexion copié';

  @override
  String get qrShowConnectionDetails => 'Afficher les détails de connexion';

  @override
  String get qrHideConnectionDetails => 'Masquer les détails de connexion';

  @override
  String get qrConnectionDetailsWarning =>
      'Ne partagez ce code qu’avec la personne avec qui vous voulez vous connecter.';

  @override
  String get ui4d2cf951 => 'Connexion…';

  @override
  String ui65393754(String p0) {
    return 'Réception… $p0 %';
  }

  @override
  String get ui76fc465e => 'Un problème est survenu';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e =>
      'Bleu électrique avec des touches ambrées chaleureuses pour les transferts.';

  @override
  String get uif39caff4 =>
      'Lueur violette sociale avec des touches bleues de connexion.';

  @override
  String get ui3c45c2e2 =>
      'Mouvement ambré avec des touches vertes vives à la fin.';

  @override
  String get ui29cc3b47 => 'Jour';

  @override
  String get ui3f412a9e => 'Éclipse';

  @override
  String get uifc321421 => 'Minuit';

  @override
  String get uic2954bc2 => 'Retour';

  @override
  String get uicd86acc3 => 'Fermer';

  @override
  String get ui9c70263c => 'Nuancier';

  @override
  String get ui35afca3b => 'Annuler';

  @override
  String get uif28e14cf => 'Envoyer';

  @override
  String get uiabcd3a39 => 'Retirer le fichier';

  @override
  String get uia0fee571 => 'Type de fichier';

  @override
  String get ui1a36a166 => 'Progression';

  @override
  String get ui826bac69 => 'Copier le code';

  @override
  String get ui5a13e946 => 'Effacer la recherche';

  @override
  String get ui500e3555 => 'Afficher le mot de passe';

  @override
  String get uicd577cde => 'Masquer le mot de passe';

  @override
  String get uid36a45c0 => 'Le partage n’est pas prêt. Veuillez réessayer.';

  @override
  String get ui71ab25f5 =>
      'Certains éléments sélectionnés n’ont pas pu être lus.';

  @override
  String get ui521fb838 => 'Remplacer les fichiers sélectionnés ?';

  @override
  String get uif18a56fc =>
      'Votre brouillon actuel sera remplacé par les fichiers de l’Explorateur.';

  @override
  String get uie4d54f63 => 'Remplacer';

  @override
  String get uic7d473a => 'Quitter Zap ?';

  @override
  String get uiac87c7d =>
      'Les transferts en cours seront interrompus. Vous pourrez les relancer à la prochaine ouverture de Zap.';

  @override
  String get uic7b3d356 => 'Quitter';

  @override
  String get ui545ead3e => 'Le presse-papiers est vide';

  @override
  String get uicdff6b87 => 'Impossible de lire le presse-papiers';

  @override
  String get uifbaf1b33 => 'Synchronisation des destinations';

  @override
  String get ui2bb86d40 =>
      'Chargement des appareils et destinations enregistrés';

  @override
  String get ui4e570d50 => 'Synchronisation des amis';

  @override
  String get ui327af582 => 'Chargement des amis et destinations partagées';

  @override
  String get uiba669c74 => 'Transfert en arrière-plan';

  @override
  String get uic60cabbb =>
      'iOS autorise environ 30 secondes : gardez l’app ouverte pour les gros fichiers.';

  @override
  String get uid3c61db7 => 'Centre de notifications';

  @override
  String get ui6d267c97 => 'Tout marquer comme lu';

  @override
  String get ui797a9445 => 'Tout effacer';

  @override
  String get ui265915f3 => 'Ignorer';

  @override
  String get uib057c8ee => 'Envoyer à l’appareil';

  @override
  String get ui766a583e => 'Démarrer le transfert';

  @override
  String get uif629ec3e => 'Liste de configuration';

  @override
  String get ui27ad7c16 => 'Coller depuis le presse-papiers';

  @override
  String get ui381d190f => 'Notifications';

  @override
  String get ui9cb97ca5 => 'Passer en invisible';

  @override
  String get ui48363871 =>
      'Vos amis vous verront hors ligne jusqu’à ce que vous réactiviez cette option. Les transferts que vous lancez continuent de fonctionner.';

  @override
  String get ui24d8dcdf => 'Impossible de mettre à jour votre statut';

  @override
  String get ui48ef35cc => 'Vérifiez votre connexion et réessayez.';

  @override
  String get uie9ec213f => 'Actions rapides';

  @override
  String get ui8f185e21 => 'Envoyer un texte ou un lien';

  @override
  String get ui6bbd49b1 => 'Partagez notes et liens';

  @override
  String get ui34f48578 => 'Envoyer des fichiers';

  @override
  String get uieae74749 => 'Partagez n’importe quel fichier ou média';

  @override
  String get ui13badd69 => 'Recevoir des fichiers';

  @override
  String get ui94f2d1a3 => 'Afficher le QR code pour se connecter';

  @override
  String get ui334aaf1b => 'Scanner un QR';

  @override
  String get uiadef371b => 'Scannez le QR code d’un appareil';

  @override
  String get ui4b058728 => 'Paramètres';

  @override
  String get ui4c7552b0 => 'Gérer les préférences';

  @override
  String get ui50e888fe => 'Récents';

  @override
  String get ui708cee6e => 'Aucune activité récente';

  @override
  String get ui9e549ac6 => 'Vos transferts terminés apparaîtront ici.';

  @override
  String get ui5213420e => 'Consultez votre boîte de réception';

  @override
  String get ui679a51e9 => 'Réinitialiser le mot de passe';

  @override
  String uidcd01328(String p0) {
    return 'Nous avons envoyé un lien de réinitialisation à $p0';
  }

  @override
  String get ui1742ce50 =>
      'Saisissez votre e-mail et nous vous enverrons un lien de réinitialisation.';

  @override
  String get ui5b7ba2af => 'Retour à la connexion';

  @override
  String get ui43352167 => 'E-mail';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Veuillez saisir votre e-mail';

  @override
  String get uib3bf70c => 'Veuillez saisir un e-mail valide';

  @override
  String get uie10f2988 => 'Envoyer le lien';

  @override
  String get ui16437fb6 => 'Nom d’utilisateur enregistré';

  @override
  String get uif074a3a2 => 'Ce nom d’utilisateur n’est plus disponible';

  @override
  String get ui1086715 => 'Choisissez un autre nom d’utilisateur et réessayez.';

  @override
  String get uife04fc0 => 'Impossible d’enregistrer le nom d’utilisateur';

  @override
  String get uiddea5a0d => 'Choisissez votre nom d’utilisateur';

  @override
  String get uif86cc04a =>
      'Un nom d’utilisateur unique permet à vos amis de vous trouver sur Zap.';

  @override
  String get uiab43d664 => 'Continuer';

  @override
  String get ui1ed888f4 => 'Connectons-nous';

  @override
  String get ui377594b4 => 'Commencez avec un compte enregistré';

  @override
  String get ui2cc30838 => 'Mot de passe';

  @override
  String get uif8b9b41 => 'Veuillez saisir votre mot de passe';

  @override
  String get uic936ae54 =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get ui844e6efc => 'Se souvenir de moi';

  @override
  String get uie2619568 => 'Mot de passe oublié ?';

  @override
  String get ui744be623 => 'Se connecter';

  @override
  String get ui50dc6622 => 'Créer un compte';

  @override
  String get ui54251ef9 => 'Créez un compte pour continuer';

  @override
  String get ui3ec793ba => 'E-mail de vérification envoyé.';

  @override
  String get uid92a8284 => 'E-mail vérifié. Ouverture de Zap.';

  @override
  String get ui39cc21f6 => 'Vérification toujours en attente.';

  @override
  String get ui50ec3767 => 'Vérifiez votre e-mail';

  @override
  String get ui8904008f =>
      'Ouvrez le lien que nous avons envoyé, puis revenez ici.';

  @override
  String get uifdf49204 => 'Vérifier l’état de la vérification';

  @override
  String ui45102e8a(String p0) {
    return 'Renvoyer l’e-mail ($p0 s)';
  }

  @override
  String get ui329d64e6 => 'Renvoyer l’e-mail';

  @override
  String get ui7f914f2a => 'Saisissez une adresse e-mail valide.';

  @override
  String get uif481a681 => 'L’e-mail ou le mot de passe est incorrect.';

  @override
  String get ui8e631098 =>
      'Vérifiez votre e-mail et votre mot de passe, puis réessayez.';

  @override
  String get uid3bc332e => 'Ce compte a été désactivé.';

  @override
  String get ui956341cc =>
      'Impossible de créer le compte. Essayez de vous connecter ou utilisez un autre e-mail.';

  @override
  String get uic9e0e45c => 'Choisissez un mot de passe plus robuste.';

  @override
  String get ui3d1de66e =>
      'Trop de tentatives. Patientez un instant et réessayez.';

  @override
  String get ui12b2ce2a =>
      'La connexion par e-mail et mot de passe n’est pas activée.';

  @override
  String get uidac1b838 =>
      'Cette méthode de connexion est déjà liée à un autre compte.';

  @override
  String get uia7731081 => 'Veuillez vous reconnecter pour continuer.';

  @override
  String get ui637088ba => 'Ce lien a expiré. Demandez-en un nouveau.';

  @override
  String get uia20799ab => 'Ce lien n’est plus valide. Demandez-en un nouveau.';

  @override
  String get ui1553cfbc =>
      'Ce nom d’utilisateur est déjà pris. Veuillez en choisir un autre.';

  @override
  String get ui3cf999d2 =>
      'Le nom d’utilisateur ne respecte pas les exigences.';

  @override
  String get uib583a9e3 => 'Le format du nom d’utilisateur n’est pas valide.';

  @override
  String get uib3c04cad =>
      'Vous n’avez pas l’autorisation d’effectuer cette action.';

  @override
  String get uiad7b0fa9 => 'Veuillez vous connecter pour continuer.';

  @override
  String get ui452214db =>
      'Service temporairement indisponible. Réessayez plus tard.';

  @override
  String get ui24546606 => 'Mise à jour installée';

  @override
  String ui98f5003c(String p0) {
    return 'Le correctif $p0 a été téléchargé. Redémarrez Zap pour terminer la mise à jour.';
  }

  @override
  String get uic309c973 =>
      'Une nouvelle mise à jour a été téléchargée. Redémarrez Zap pour terminer de l’appliquer.';

  @override
  String get ui8dfd6c42 => 'Démarrage de Zap…';

  @override
  String get uibbcf88 => 'Ouverture de Zap…';

  @override
  String get uid36ed6cc => '3 à 20 lettres, chiffres ou tirets bas';

  @override
  String get ui1c08d4d9 => 'Nom d’utilisateur';

  @override
  String get uic6127a81 => 'votre_pseudo';

  @override
  String get ui373bfc47 => 'Utilisez 3 à 20 lettres, chiffres ou tirets bas';

  @override
  String get uiacf22070 => 'Choisissez un nom d’utilisateur disponible';

  @override
  String get ui56a785a9 => 'Me laisser trouver par nom d’utilisateur';

  @override
  String get uid450faf4 =>
      'Ce réglage est indépendant de la recherche par e-mail et peut être modifié plus tard.';

  @override
  String get uif88ce2e9 => 'Robustesse du mot de passe';

  @override
  String get ui49614039 => 'J’accepte les conditions générales';

  @override
  String get ui2e6acad => 'Conditions requises';

  @override
  String get ui909885ac => 'Veuillez accepter les conditions générales.';

  @override
  String get uid0c9f614 =>
      'E-mail de vérification envoyé. Consultez votre boîte de réception.';

  @override
  String get ui9010932f => 'Nom complet';

  @override
  String get ui45e079f8 => 'Jean Dupont';

  @override
  String get ui55f3e10b => 'Veuillez saisir votre nom';

  @override
  String get ui5ad9dc20 => 'Confirmer le mot de passe';

  @override
  String get uia8bf4976 => 'Les mots de passe ne correspondent pas';

  @override
  String get ui2c681f6f => 'Recherche impossible pour le moment';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 demandes acceptées';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 demandes acceptées';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 demandes refusées';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 demandes refusées';
  }

  @override
  String get ui1b6055cb => 'Retirer cet ami';

  @override
  String uie3423280(String p0) {
    return 'Voulez-vous vraiment retirer $p0 ?';
  }

  @override
  String get ui21a5901d => 'Retirer';

  @override
  String get ui690f1139 => 'Bloquer l’utilisateur';

  @override
  String ui36189d23(String p0) {
    return 'Bloquer $p0 ? Cette personne ne pourra plus vous trouver ni vous envoyer de nouvelles demandes.';
  }

  @override
  String get uibd074002 => 'Bloquer';

  @override
  String get uib0a2dbb9 => 'Impossible de bloquer l’utilisateur';

  @override
  String get ui1e440972 =>
      'Recherchez d’abord une personne que vous pouvez ajouter';

  @override
  String get ui765bc5a9 => 'Recherche par e-mail';

  @override
  String get ui3c2dfe59 => 'Masqué';

  @override
  String get ui9dada1a2 =>
      'On peut vous trouver grâce au début de votre adresse e-mail.';

  @override
  String get ui8acc49b4 =>
      'Votre profil n’apparaîtra pas dans la recherche par e-mail de Trouver des personnes.';

  @override
  String get uif955511d => 'Trouver des personnes';

  @override
  String get ui6e1e19e9 => 'Rechercher par pseudo ou e-mail';

  @override
  String get ui63cc7b7a => 'Amis';

  @override
  String get ui65720d51 => 'Gérez vos connexions et vos demandes';

  @override
  String get ui47a22ca6 => 'Demande d’ami envoyée';

  @override
  String get ui499ffd12 => 'Nouvelle demande d’ami';

  @override
  String uie3932ed8(String p0) {
    return '$p0 vous a envoyé une demande d’ami.';
  }

  @override
  String get ui8e251a0d => 'Ami retiré';

  @override
  String get ui83750471 => 'Échec du retrait de l’ami';

  @override
  String get uia12c6979 => 'Échec de la mise à jour du favori';

  @override
  String get uid4027991 => 'Demande d’ami acceptée';

  @override
  String get uid349b94e => 'Échec de l’acceptation de la demande';

  @override
  String get ui3bde9a3a => 'Demande d’ami refusée';

  @override
  String get ui584d551d => 'Échec du refus de la demande';

  @override
  String get ui84cf15cb => 'Demande d’ami annulée';

  @override
  String get ui266258b4 => 'Échec de l’annulation de la demande';

  @override
  String get uif4392052 => 'Utilisateur bloqué';

  @override
  String get ui33be84c3 => 'Utilisateur débloqué';

  @override
  String get ui71322d9f => 'Détails de l’ami';

  @override
  String get ui13788018 => 'Partage rapide de fichiers';

  @override
  String get ui95ed8147 => 'Retirer des favoris';

  @override
  String get ui90dc84ec => 'Ajouter aux favoris';

  @override
  String get ui67624834 => 'Rechercher des amis';

  @override
  String get ui5cf817d2 => 'Reçues';

  @override
  String get ui3171a39a => 'Actions groupées';

  @override
  String get ui74b18739 => 'Accepter toutes les demandes ?';

  @override
  String ui4ecbf2b9(String p0) {
    return '$p0 demandes reçues seront acceptées.';
  }

  @override
  String get ui77e04f49 => 'Refuser toutes les demandes ?';

  @override
  String uib763d4a9(String p0) {
    return '$p0 demandes reçues seront refusées.';
  }

  @override
  String get uie28dfb9f => 'Envoyées';

  @override
  String get uia183c9ef => 'Confirmer';

  @override
  String get ui3074e04b => 'Plus d’actions';

  @override
  String get uif42ffecf => 'Hors ligne ou invisible';

  @override
  String get ui50b26149 => 'Accepter';

  @override
  String get ui58eaef39 => 'Refuser';

  @override
  String get uif47caeb8 => 'Trouvez instantanément les appareils à proximité';

  @override
  String get ui4b7508ea =>
      'Les appareils de votre Wi-Fi local ou point d’accès apparaissent tout de suite. Pas de code d’association, aucune friction.';

  @override
  String get uiecaa0a37 => 'Aucune association requise';

  @override
  String get ui3b47703b => 'Wi-Fi local et point d’accès';

  @override
  String get ui91174e97 => 'Android et Windows';

  @override
  String get ui8da5a8b1 => 'Envoyez tout, sans compression';

  @override
  String get uibe5273e7 =>
      'Photos RAW, vidéos 4K, dossiers complets et grosses archives. Tout arrive identique, bit pour bit.';

  @override
  String get ui23b67f3b => '4K et RAW d’origine';

  @override
  String get ui8cd313dd => 'Aucune limite de taille';

  @override
  String get ui2d382b77 => 'Dossiers complets';

  @override
  String get uic6706d3a => 'Vitesse maximale, sans détour par le cloud';

  @override
  String get ui8dca926a =>
      'Les fichiers passent directement d’un appareil à l’autre à pleine bande passante locale. Rien ne transite par un serveur cloud.';

  @override
  String get uiad890318 => 'Jusqu’à 100+ Mo/s';

  @override
  String get ui9cc40c3b => 'Zéro stockage cloud';

  @override
  String get uibc3af3b2 => 'Fonctionne hors ligne';

  @override
  String get uidf37cdd1 => 'Privé par conception';

  @override
  String get ui4b56bf67 =>
      'Connexion pair à pair directe avec vérification cryptographique. Vos transferts ne quittent jamais la pièce.';

  @override
  String get uia7f835fc => 'Vérifié de bout en bout';

  @override
  String get ui15661eb9 => '100 % sur l’appareil';

  @override
  String get ui4265a5f2 => 'Lien P2P direct';

  @override
  String get uie83ca5ee => 'Commencer';

  @override
  String get ui65f50b6b => 'Lancer la liste de configuration';

  @override
  String get ui49e4f6f5 => 'Qualité intégrale';

  @override
  String get ui9570ab7e => 'P2P direct';

  @override
  String get uid8afe88c =>
      'Le partage des journaux n’est pas disponible sur le web';

  @override
  String get ui6241dfc => 'Service de journaux indisponible';

  @override
  String get uic595853 => 'Aucun fichier journal pour le moment';

  @override
  String get uid7ecab2a => 'Le fichier journal est vide';

  @override
  String get ui47971dfd =>
      'L’effacement des journaux n’est pas disponible sur le web';

  @override
  String get uid012157a => 'Journaux effacés';

  @override
  String get ui5bce1716 => 'Export généré';

  @override
  String get ui2ffbfcdc => 'Impossible de générer l’export';

  @override
  String get ui9c9a92a1 => 'Compte supprimé';

  @override
  String get ui644e46a1 => 'Impossible de supprimer le compte';

  @override
  String get ui76a85421 => 'Supprimer le compte';

  @override
  String get ui5a7b4d74 => 'Confirmation';

  @override
  String get uicfeba444 => 'Saisissez DELETE';

  @override
  String get ui7b5830fd => 'Saisissez votre mot de passe';

  @override
  String get uid8100383 => 'Supprimer définitivement';

  @override
  String get ui40192f12 => 'Compte et données';

  @override
  String get ui68ed19b4 => 'Zone de danger';

  @override
  String get ui4cbbbdfc => 'Demander un export';

  @override
  String get uie87485d0 => 'Export prêt';

  @override
  String get ui6964bb19 => 'Télécharger';

  @override
  String get ui37cb16ff => 'Politique de confidentialité';

  @override
  String get ui70ad7706 => 'Rechercher des mises à jour';

  @override
  String get uif6458364 => 'Copier l’e-mail';

  @override
  String get ui88c6d8b5 => 'Se déconnecter';

  @override
  String get ui114b5092 => 'Se déconnecter de Zap sur cet appareil ?';

  @override
  String get uicd17328e => 'Profil';

  @override
  String get ui81f51acc => 'App';

  @override
  String get ui58fd874f => 'Transferts';

  @override
  String get ui9ea4ff9 => 'Connexion';

  @override
  String get ui31018b9f => 'Apparence';

  @override
  String get uida76db83 => 'Confidentialité et visibilité';

  @override
  String get uifb84c56c => 'Compte et sécurité';

  @override
  String get ui837a3d6 => 'Configuration';

  @override
  String get ui18916907 => 'Assistance et à propos';

  @override
  String get uia0c93121 => 'Accès aux photos et fichiers';

  @override
  String get ui6a53f14d =>
      'Choisissez les fichiers à envoyer et un dossier pour les fichiers reçus.';

  @override
  String get ui1684f7fd => 'Association par QR avec l’appareil photo';

  @override
  String get uibb8748ee =>
      'Pour associer des appareils en scannant des QR codes.';

  @override
  String get uied8c0511 => 'Notifications en arrière-plan';

  @override
  String get ui8693f92b =>
      'Pour vous prévenir quand les transferts se terminent en arrière-plan.';

  @override
  String get ui363398db => 'Aucun export généré pour le moment';

  @override
  String get uiff45ebb4 => 'E-mail de l’assistance copié';

  @override
  String get uie90c6bba => 'Envoyez votre premier fichier';

  @override
  String get ui829f4dad => 'Ajoutez un ami';

  @override
  String get ui3c004cbe => 'Configurez les alertes de transfert';

  @override
  String get ui9978a05f => 'Scannez un QR code';

  @override
  String get ui547179c9 => 'Connectez un récepteur QR';

  @override
  String get ui9eacf9c8 => 'Personnalisez profil et avatar';

  @override
  String get uibc3b88aa => 'En ligne';

  @override
  String get ui31c91431 => 'Afficher mon QR';

  @override
  String get ui27acf320 => 'Appareils';

  @override
  String get ui6c31e08c => 'Modifier le profil';

  @override
  String uid479447a(String p0) {
    return 'Envoyer un lien de réinitialisation du mot de passe à $p0 ?';
  }

  @override
  String get ui54c6f521 => 'Envoyer le lien';

  @override
  String get ui38e640cf => 'E-mail de réinitialisation envoyé';

  @override
  String get ui336da2ba => 'Échec de l’envoi de l’e-mail de réinitialisation';

  @override
  String get ui54d2ca80 => 'Données du compte et export';

  @override
  String get uia4b2c4d7 =>
      'Exportez l’historique des transferts ou gérez les données du compte';

  @override
  String ui6d09e012(String p0) {
    return 'Envoyer un lien de réinitialisation à $p0';
  }

  @override
  String get ui8a2b0259 => 'Choisir la langue';

  @override
  String get uif93c7238 => 'Choisir le thème';

  @override
  String get ui4eaf7c92 => 'Thème';

  @override
  String get ui9a73db9b => 'Langue';

  @override
  String uid238c97c(String p0) {
    return 'Actuelle : $p0';
  }

  @override
  String get uid1d5de63 => 'Routage de la connexion';

  @override
  String get ui70ef668d => 'Paramètres de routage mis à jour';

  @override
  String get uifc85b24a => 'Automatique (recommandé)';

  @override
  String get uicfe7e163 =>
      'Choisit automatiquement l’itinéraire le plus rapide disponible.';

  @override
  String get ui22fab1fb => 'Forcer le réseau local (LAN)';

  @override
  String get ui1569be44 =>
      'Connexions directes uniquement. Les relais Internet sont désactivés.';

  @override
  String get ui98651be4 => 'Relais de confidentialité (TURN uniquement)';

  @override
  String get ui71aeb879 =>
      'Fait passer tout le trafic par des serveurs relais. Masque votre IP.';

  @override
  String get uieaa9a274 => 'Serveurs STUN/TURN personnalisés';

  @override
  String get ui71c0f1f0 =>
      'stun:my-server.com:3478\n(un par ligne, facultatif)';

  @override
  String get ui61efb279 => 'Enregistrer les modifications';

  @override
  String get ui7d7f936a => 'Automatique (meilleur itinéraire)';

  @override
  String get uib66ebd5a => 'Paramètres de connexion avancés';

  @override
  String get ui2bf6e11a =>
      'Impossible de mettre à jour les paramètres du bureau. Veuillez réessayer.';

  @override
  String get uidb418603 => 'Comportement sur ordinateur';

  @override
  String get ui3a50cdbd => 'À la fermeture de Zap';

  @override
  String get uibf2098b8 => 'Lancer au démarrage de Windows';

  @override
  String get uic9d7cf4d => 'Ajouter Zap au menu Envoyer vers de l’Explorateur';

  @override
  String get uia61983c1 => 'Transferts terminés';

  @override
  String get uie72ef35f => 'Notifier quand des fichiers sont terminés';

  @override
  String get uic07e2bc4 => 'Demandes de transfert';

  @override
  String get ui23d195e1 => 'Alerter pour les fichiers entrants';

  @override
  String get uid40ba662 => 'Effets sonores';

  @override
  String get ui9398a773 =>
      'Jouer un son quand un transfert se termine ou échoue';

  @override
  String get uiaf2641f5 => 'Retour haptique';

  @override
  String get uic21b5ad6 => 'Vibration aux touches et aux résultats';

  @override
  String get uiecb1db73 => 'Heures calmes et exceptions';

  @override
  String get ui442ba761 =>
      'Planifiez des plages calmes et configurez des alertes par ami';

  @override
  String get uib9d1cbf9 =>
      'Recherche par pseudo, visibilité de l’e-mail, invitations et utilisateurs bloqués';

  @override
  String get uia2e83a6c => 'Configurer les autorisations et options';

  @override
  String get uid3dc12ac => 'Contacter l’assistance';

  @override
  String get ui541948d9 => 'Lisez nos engagements de confidentialité';

  @override
  String get ui51325705 => 'Signaler un problème';

  @override
  String get uie8f636f6 => 'Envoyer des journaux ou un avis par e-mail';

  @override
  String get uid98ffb79 => 'À propos de Zap';

  @override
  String get uie0635379 => 'Version et mentions légales';

  @override
  String get ui9ccbf986 => 'Emplacement d’enregistrement par défaut';

  @override
  String get uic4e2f181 => 'Chargement…';

  @override
  String get ui254f60a5 => 'Sélection…';

  @override
  String get uia1de2fdd => 'Modifier';

  @override
  String get uie1eb1c2f => 'Gestion des doublons';

  @override
  String get uib10902e => 'Action pour les fichiers existants';

  @override
  String get ui509b7286 => 'Acceptation automatique des amis';

  @override
  String get uieeb2e737 => 'Ignorer la confirmation pour les amis de confiance';

  @override
  String get ui87c520ea => 'Données et stockage';

  @override
  String get ui2f9e56fd => 'Total des transferts';

  @override
  String get ui8ff341c9 => 'Données envoyées';

  @override
  String get ui1ebf690 => 'Données reçues';

  @override
  String get uife7aeb98 => 'Total des données transférées';

  @override
  String get uie54b24e9 => 'Effacer l’historique des transferts';

  @override
  String get ui10a76e23 => 'Effacer l’historique ?';

  @override
  String get ui6cd71667 =>
      'Tous les enregistrements de l’historique des transferts seront définitivement supprimés.';

  @override
  String get ui4a57fc2 => 'Effacer';

  @override
  String get uif77ba266 => 'Historique des transferts effacé';

  @override
  String get uic737aba3 => 'Le nom ne peut pas être vide';

  @override
  String get ui2247edc5 => 'Profil mis à jour';

  @override
  String get uia2efbfb7 => 'Échec de la mise à jour du profil';

  @override
  String get ui4e167b8c => 'Nom affiché';

  @override
  String get uida35da87 => 'Saisissez votre nom';

  @override
  String get ui319d40af => 'Impossible de modifier le nom d’utilisateur';

  @override
  String get ui7dbb062c =>
      'Il est peut-être déjà pris. Choisissez-en un autre et réessayez.';

  @override
  String get ui9560812f => 'Modifier le nom d’utilisateur';

  @override
  String get ui4d2d5d68 => 'Enregistrer';

  @override
  String get uibe88f667 =>
      'Autorisation système et préférences d’alerte dans l’app';

  @override
  String get ui66fb0320 => 'Préférences d’alerte dans l’app';

  @override
  String get uic663e65c =>
      'Ces options sont enregistrées sur cet appareil et ne modifient que ce qu’affiche Zap.';

  @override
  String get uie1ff4a96 => 'Demandes de transfert entrantes';

  @override
  String get ui87ace084 =>
      'Affiche une alerte quand quelqu’un veut vous envoyer un fichier.';

  @override
  String get ui84605b6d => 'Progression du transfert';

  @override
  String get ui5d8a3798 => 'Affiche des mises à jour pendant un transfert.';

  @override
  String get ui970e09a8 => 'Fin du transfert';

  @override
  String get uibd5cf30d => 'Affiche une alerte finale à la fin du transfert.';

  @override
  String get ui721abce4 => 'Heures calmes';

  @override
  String get ui9eedccd0 =>
      'Coupe toutes les notifications pendant cette plage horaire locale.';

  @override
  String get uia5605bc0 => 'Début (HH:mm)';

  @override
  String get uid596144d => 'Fin (HH:mm)';

  @override
  String get uic08934ed => 'Effacer les heures calmes';

  @override
  String get uia61b1804 => 'Enregistrer la plage';

  @override
  String get ui79d57a06 => 'Exceptions avancées';

  @override
  String get uiea0dd92d => 'Activez des exceptions par ami ou par appareil.';

  @override
  String get ui2eed3132 => 'Exceptions par ami';

  @override
  String get ui99605347 => 'Autorise des règles de notification par contact.';

  @override
  String get ui25d3a27d => 'Gérer les règles des amis';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 configurées';
  }

  @override
  String get ui5c7cd9d8 => 'Exceptions par appareil';

  @override
  String get ui3e9afb6a =>
      'Autorise des règles de notification propres à un appareil cible.';

  @override
  String get ui97aa1d3 => 'Gérer les règles des appareils';

  @override
  String get ui760aaee6 => 'Notifications activées';

  @override
  String get ui43bcacf1 =>
      'Les notifications sont toujours désactivées. Vous pourrez les activer plus tard dans les paramètres système.';

  @override
  String get uif66eef1d =>
      'Impossible d’enregistrer les préférences de notification';

  @override
  String get uid5487daf => 'Règles de notification des amis';

  @override
  String get uif998f5a9 => 'Règles de notification des appareils';

  @override
  String get ui340586f3 => 'Demandes';

  @override
  String get uieb58d4c7 => 'Fin';

  @override
  String get uifff00206 =>
      'Gérez la visibilité par pseudo et e-mail, les demandes et les blocages';

  @override
  String get uiedfc4af6 => 'Aucun nom d’utilisateur défini';

  @override
  String get uia9ac1cbb => 'Me trouver par nom d’utilisateur';

  @override
  String get uia70e3092 =>
      'On peut trouver votre compte par le début de votre nom d’utilisateur. Cela ne change pas la visibilité dans la recherche par e-mail.';

  @override
  String get ui1ac70285 => 'Accepter les nouvelles demandes d’ami';

  @override
  String get ui432b5f5c =>
      'Désactivez pour ne plus recevoir de nouvelles demandes via Trouver des personnes et QR.';

  @override
  String get ui21e3bb05 => 'Afficher mon statut en ligne';

  @override
  String get ui9e3aa962 =>
      'Désactivez pour apparaître hors ligne auprès de vos amis pendant que vous utilisez Zap.';

  @override
  String get ui987c7d5f => 'Débloquer';

  @override
  String get ui1ed50feb => 'Tous les fichiers';

  @override
  String get ui277ef7e2 => 'Abandonner les fichiers sélectionnés ?';

  @override
  String get uifbcf46f0 =>
      'Un lot de transfert est prêt. Si vous quittez maintenant, les fichiers sélectionnés seront retirés.';

  @override
  String get ui1e706c21 => 'Abandonner';

  @override
  String get uid233d38c => 'Continuer la modification';

  @override
  String get ui4dce18e => 'Sélectionner des fichiers';

  @override
  String get ui17ec53cb => 'Images';

  @override
  String get ui63609fed => 'Vidéos';

  @override
  String get ui88971439 => 'Audio';

  @override
  String get ui8fcacbf2 => 'Docs';

  @override
  String get ui542fed8a => 'Dossiers';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 sélectionnés - total $p1';
  }

  @override
  String get uib27e438d =>
      'Choisissez d’abord les fichiers, puis une destination.';

  @override
  String get uie71d1b30 => 'Fichiers';

  @override
  String get uia6478e7c => 'Taille';

  @override
  String get ui7914d749 => 'Estimé';

  @override
  String get ui48d3f4c1 =>
      'Plus rapide sur le même Wi-Fi, plus lent via Internet.';

  @override
  String get uif99fb30d => 'Retirer les fichiers non valides';

  @override
  String get ui7c773c02 => 'Aucun fichier sélectionné';

  @override
  String get uib1bca6e =>
      'Ajoutez des fichiers ou un dossier pour constituer un lot de transfert.';

  @override
  String get uife07306 => 'Nom';

  @override
  String get uid155d06d => 'Type';

  @override
  String get uieb66e456 => 'Chemin';

  @override
  String get ui8dd31791 => 'Terminé';

  @override
  String get uib7b36609 => 'Choisir la destination';

  @override
  String get uidd45c7bb => 'Ajouter des fichiers';

  @override
  String get uiee6f9829 => 'Scanner plutôt un QR code';

  @override
  String get uiee58d1e6 => 'Fichier non valide';

  @override
  String get uic554a193 => 'La taille du fichier n’est pas valide.';

  @override
  String get uif1892a1a => 'Fichier trop volumineux';

  @override
  String ui3ee793bb(String p0) {
    return 'La taille maximale est de $p0 Go.';
  }

  @override
  String get ui625e6b4b => 'Impossible d’envoyer depuis cet appareil';

  @override
  String get ui15fdc3ba =>
      'Cet appareil ne peut pas établir de connexions directes. Mettez Zap à jour ou envoyez depuis un autre appareil.';

  @override
  String get uia7785792 => 'Ami requis';

  @override
  String get uif572bb6b => 'Vous ne pouvez envoyer des fichiers qu’à vos amis.';

  @override
  String get ui1ad8fd82 => 'Lot trop volumineux';

  @override
  String uif1a39bc(String p0) {
    return 'La taille totale dépasse $p0 Go.';
  }

  @override
  String get uiad344b0c => 'Votre ami semble hors ligne';

  @override
  String ui6683a89c(String p0) {
    return '$p0 semble hors ligne. Envoyer la demande quand même ?';
  }

  @override
  String get ui95b82514 => 'Envoyer quand même';

  @override
  String get ui81d492e6 => 'Limite atteinte';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Vous pouvez envoyer jusqu’à $p0 demande(s) par $p1 au même destinataire. Réessayez dans $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 transfert(s) en file d’attente';
  }

  @override
  String get ui6fb649ee =>
      'Le transfert n’a pas pu démarrer. Veuillez réessayer.';

  @override
  String get uie3cc5c0a => 'Retiré de la file d’attente';

  @override
  String get uifc966021 => 'Appareil pas prêt';

  @override
  String get uiae9f3da4 => 'Veuillez réessayer dans un instant.';

  @override
  String get ui9021f278 => 'En attente de la connexion de l’expéditeur…';

  @override
  String get ui92243173 => 'Transfert accepté';

  @override
  String get ui6c1f346c => 'Demande déjà traitée';

  @override
  String get ui4896335f => 'Un autre appareil l’a acceptée ou refusée.';

  @override
  String get ui14d643a6 => 'Échec de l’acceptation';

  @override
  String get uiae4bc148 =>
      'Ouvrez Zap et réessayez d’accepter dans un instant.';

  @override
  String get ui9b539395 => 'Transfert terminé.';

  @override
  String get ui7c1c51d0 => 'L’expéditeur a arrêté le transfert.';

  @override
  String get ui878b22e0 =>
      'Délai dépassé en attendant la progression de l’expéditeur.';

  @override
  String get uicdb373ba =>
      'Autorisation refusée lors de la lecture de la progression de l’expéditeur.';

  @override
  String get ui7128e835 => 'Impossible de lire la progression de l’expéditeur.';

  @override
  String ui8abd0241(String p0) {
    return 'Réception depuis $p0';
  }

  @override
  String get ui38a50b10 =>
      'Utilisation de vos réglages de réception enregistrés.';

  @override
  String get ui1aeb17a2 => 'Fichiers entrants';

  @override
  String get uiaf565765 => 'Fichier entrant';

  @override
  String get ui708f6d67 => 'Stockage insuffisant';

  @override
  String get ui9a8f1dc1 => 'Choisissez un autre dossier et réessayez.';

  @override
  String get ui7b9999aa => 'Touchez Réessayer pour continuer l’envoi.';

  @override
  String get uie8a961bd => 'Les fichiers d’origine ne sont plus disponibles.';

  @override
  String get ui18c6da5f =>
      'Les fichiers manquants ont été retirés de cette nouvelle tentative.';

  @override
  String get ui8036af59 => 'Réessayer';

  @override
  String get ui34a5f472 => 'En attente d’acceptation…';

  @override
  String get uif5910557 => 'Renvoyer';

  @override
  String get ui8d95e2ad => 'Relancer le lot';

  @override
  String get uia884d27c => 'Échec de la demande de transfert';

  @override
  String get ui3688ca7f => 'Touchez Annuler pour arrêter';

  @override
  String get ui6437cb8b => 'Relancer la connexion';

  @override
  String get uie182a7a6 => 'La connexion directe est ouverte.';

  @override
  String get ui5bfa2ae0 =>
      'Le destinataire a confirmé l’enregistrement du fichier.';

  @override
  String ui93faae63(String p0) {
    return 'Annulé par $p0.';
  }

  @override
  String get ui7cbb7401 => 'Transfert annulé.';

  @override
  String get ui9b839d1 =>
      'Autorisation refusée lors de la vérification de l’état de la demande.';

  @override
  String get ui1bae747e => 'La demande de transfert n’est plus disponible';

  @override
  String get ui61753079 => 'Le destinataire n’a pas accepté le transfert.';

  @override
  String get ui3434c2ff => 'Votre ami n’a pas accepté le transfert.';

  @override
  String get ui3e21cc4b => 'Votre ami n’a pas accepté le transfert';

  @override
  String get uia9b0c64 => 'Annulé par vous.';

  @override
  String get uidc1b10a2 => 'Annulé par vous';

  @override
  String get ui35eb80b5 => 'Transfert annulé';

  @override
  String get uif93b3e8e => 'Délai de connexion dépassé. Veuillez réessayer.';

  @override
  String get uidf515d7 => 'Annuler le transfert ?';

  @override
  String uib454ab75(String p0) {
    return 'Cela arrêtera $p0 et mettra fin à la session en cours.';
  }

  @override
  String get ui8228f82b => 'Poursuivre le transfert';

  @override
  String get ui5f355512 => 'Annuler le transfert';

  @override
  String get ui6d23bbbc => 'Arrêt du transfert…';

  @override
  String get uib6e11c0e => 'Fichier reçu';

  @override
  String get ui538b10e9 => 'Ouvrir';

  @override
  String get ui63890d31 => 'Afficher dans le dossier';

  @override
  String get uia130993f => 'Un autre transfert est en cours';

  @override
  String get ui17da6d71 => 'Terminez le transfert en cours, puis réessayez.';

  @override
  String ui10380094(String p0) {
    return 'Session en cours : $p0';
  }

  @override
  String get ui3f5decad => 'Fichier et historique supprimés';

  @override
  String get uifd4a0565 => 'Retiré de l’historique';

  @override
  String get uia8594442 => 'Le fichier n’est plus disponible';

  @override
  String get uibd78d3a1 =>
      'L’ouverture n’est pas disponible sur cette plateforme';

  @override
  String get ui7607c754 =>
      'L’affichage dans le dossier n’est pas disponible sur cette plateforme';

  @override
  String uie369b5f1(String p0) {
    return 'L’appareil « $p0 » s’est reconnecté. Reprise du transfert échoué…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Votre ami « $p0 » est en ligne. Reprise du transfert échoué…';
  }

  @override
  String get ui9ed8952 => 'Les fichiers sélectionnés ne sont plus disponibles';

  @override
  String uic2540667(String p0) {
    return '$p0 fichiers prêts à être renvoyés';
  }

  @override
  String get uifed724f6 =>
      'Fichier prêt. Choisissez une destination pour l’envoyer.';

  @override
  String get uiba26331a => 'Le lot n’est plus disponible';

  @override
  String get uic658d87d => 'Les fichiers ne sont plus disponibles';

  @override
  String ui56056156(String p0) {
    return 'Nouvel envoi à $p0…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 fichiers';
  }

  @override
  String get uia2a24532 => 'Détails du fichier et du transfert';

  @override
  String get uic6ad2d39 => 'Informations sur le fichier';

  @override
  String get ui84aecf35 => 'État sur le disque';

  @override
  String get ui789c166c => 'Disponible localement';

  @override
  String get ui21b18e23 => 'Absent de l’appareil';

  @override
  String get uifd6a4df1 => 'Chemin de stockage';

  @override
  String get ui8f1204 => 'Informations sur le transfert';

  @override
  String get ui61fefc0a => 'Sens';

  @override
  String get ui1e9b3a8b => 'Fichier envoyé';

  @override
  String get uifb1b510 => 'Fichier reçu';

  @override
  String get ui3d8e8284 => 'Correspondant';

  @override
  String get ui282db3b3 => 'Terminé le';

  @override
  String get ui6ed44af3 => 'Itinéraire du transfert';

  @override
  String get uic2fe21db => 'Sécurité';

  @override
  String get ui5a874e8 => 'Chiffré de bout en bout';

  @override
  String get uic01ba290 => 'Connexion standard';

  @override
  String get uibd385078 => 'Copié dans le presse-papiers';

  @override
  String get uiaf6bd13a => 'Reprise auto à la reconnexion';

  @override
  String get ui53557dd =>
      'Lance le transfert automatiquement dès que l’autre appareil est en ligne';

  @override
  String get ui210d68ec => 'Partager le reçu';

  @override
  String get ui2514b55c => 'Renvoyer le fichier';

  @override
  String get ui74b93237 => 'Reçu exporté';

  @override
  String get ui2094b3ad => 'Impossible d’exporter la preuve';

  @override
  String get ui500bcacd => 'Le chemin du fichier n’est pas valide';

  @override
  String get ui1acb7a85 => 'Impossible d’ouvrir le fichier';

  @override
  String get ui8d6d2c2f => 'Échec de l’ouverture du fichier';

  @override
  String get ui59caa9be => 'Impossible de partager le fichier';

  @override
  String get ui3e890e04 => 'Ouvrir dans…';

  @override
  String get ui4f856dd8 => 'Partager';

  @override
  String get uiec24245 => 'Détails';

  @override
  String get uie3e47f => 'Le fichier n’existe plus sur le disque';

  @override
  String get uiff50eb3 => 'Aperçu non pris en charge pour ce type de fichier';

  @override
  String get ui7beee351 => 'Supprimer les fichiers';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 transferts sélectionnés seront définitivement supprimés de cet appareil et retirés de l’historique.';
  }

  @override
  String get ui5797ea6a => 'Supprimer';

  @override
  String get uie7409664 => 'Aucun transfert pour l’instant';

  @override
  String get uie7ed6381 =>
      'Les transferts terminés, échoués, expirés et annulés apparaîtront ici pour que vous puissiez les rouvrir, les renvoyer et les récupérer rapidement.';

  @override
  String get ui3f5279c5 => 'Données';

  @override
  String get ui9c85df05 => 'Ouvrir le fichier';

  @override
  String get ui136a35ae => 'Voir les détails';

  @override
  String get uib26d54ce => 'Sélection / Action groupée';

  @override
  String get ui5f9ef9c3 => 'Retirer de l’historique';

  @override
  String get uicc200e59 => 'Inconnu';

  @override
  String get uif333e253 => 'Chiffré';

  @override
  String get ui7d96597f => 'Historique';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 transferts  •  $p1 envoyés  •  $p2 de volume';
  }

  @override
  String get ui3813826e => 'Effacer l’historique';

  @override
  String get uic8612678 => 'Supprimer le fichier';

  @override
  String uiea033631(String p0) {
    return '« $p0 » sera définitivement supprimé de cet appareil et retiré de l’historique.';
  }

  @override
  String get uid485938d => 'Ouvrir avec…';

  @override
  String get ui1236df3e => 'Partager le fichier';

  @override
  String get ui38781f66 => 'Renvoyer le lot';

  @override
  String get ui121c8c1e => 'Renvoyer';

  @override
  String get ui5d8d5261 => 'Accepté automatiquement (appareil de confiance)';

  @override
  String uid2ed9494(String p0) {
    return 'Enregistrement dans $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Téléchargement de $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Préparation de l’appareil sélectionné pour la réception automatique.';

  @override
  String get ui1c278f46 =>
      'L’appareil destinataire a confirmé l’enregistrement du fichier.';

  @override
  String get uibf2605b5 =>
      'L’appareil destinataire ne s’est pas connecté à temps.';

  @override
  String get ui7ecf7d6a => 'Délai de connexion dépassé';

  @override
  String get ui9d6aad16 => 'Vérifiez votre réseau et réessayez.';

  @override
  String get ui57610f00 => 'Échec de l’annulation du transfert';

  @override
  String get ui7a27ff7d => 'Scanner le code';

  @override
  String get ui912a6556 => 'Saisir le code';

  @override
  String get ui5d7875 => 'Code ou lien de connexion';

  @override
  String get uidb89a899 => 'Se connecter';

  @override
  String ui69e2109a(String p0) {
    return 'Envoi à $p0';
  }

  @override
  String get ui213e90fa => 'Réessayer';

  @override
  String get ui14f08730 => 'Code manuel';

  @override
  String get ui87f62cb7 => 'Vérification…';

  @override
  String get uicc19f4c0 => 'Mon code';

  @override
  String get ui9662f8e6 => 'Lien copié dans le presse-papiers';

  @override
  String get uia15f37e4 => 'Copier le lien de connexion';

  @override
  String get ui8aa23e3f => 'Masquer les détails';

  @override
  String get uidc152062 => 'Afficher les détails';

  @override
  String get ui81adfaaa => 'Code de connexion copié';

  @override
  String get ui26237259 =>
      'Le code de connexion doit commencer par « Zap://connect »';

  @override
  String get uia726bd10 => 'Format de code de connexion non valide';

  @override
  String get uid1dcc966 =>
      'Il manque des informations obligatoires dans le code de connexion';

  @override
  String get ui1db070cf =>
      'Il manque les informations utilisateur dans le code de connexion. Collez le lien complet.';

  @override
  String uifeb00abc(String p0) {
    return 'Connexion à $p0…';
  }

  @override
  String get uidfbac333 =>
      'Appareil pas encore enregistré. Réessayez dans un instant.';

  @override
  String get ui91379574 => 'Vous devez être connecté pour vous connecter';

  @override
  String get ui70048249 => 'Échec du traitement du code de connexion';

  @override
  String get uic5358468 => 'Scanner un QR code';

  @override
  String get uida059c79 => 'Pointez l’appareil photo vers un QR code Zap';

  @override
  String ui330fe8a5(String p0) {
    return 'Envoyer à $p0 ?';
  }

  @override
  String get ui86b3c8a8 =>
      'Vérifiez le nom sur l’autre appareil avant d’envoyer.';

  @override
  String get ui65293d55 => 'Connexion manuelle';

  @override
  String get uia16fe8e4 =>
      'Le scan QR n’est pas disponible sur cette plateforme. Saisissez le code de connexion manuellement :';

  @override
  String get uicbc2fe2 => 'Code de connexion';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Autorisation de l’appareil photo requise';

  @override
  String get uid014e1bd =>
      'L’accès à l’appareil photo est bloqué dans les paramètres système. Ouvrez les Paramètres pour l’activer ou saisissez le code de connexion manuellement.';

  @override
  String get uic55522fc =>
      'L’accès à l’appareil photo est nécessaire pour scanner des QR codes. Ouvrez les Paramètres pour l’activer ou saisissez le code de connexion manuellement.';

  @override
  String get ui1336b4d6 => 'Ouvrir les paramètres';

  @override
  String get ui34462 => 'Saisir manuellement';

  @override
  String get uif96641ba => 'Sélectionnez d’abord les fichiers à partager';

  @override
  String get ui79b86482 => 'Choisir un appareil à proximité';

  @override
  String get ui14c7dcec => 'Connecté avec votre compte';

  @override
  String ui5f6451c1(String p0) {
    return 'Appareil $p0';
  }

  @override
  String get uiad97af38 => 'En attente de la connexion active.';

  @override
  String get uidb6dc985 => 'Lot annulé par l’utilisateur.';

  @override
  String ui24e3c7be(String p0) {
    return 'Fichier illisible ignoré : $p0';
  }

  @override
  String get uif5dcb0bb => 'Choisir un ami';

  @override
  String get ui6d441aba => 'Connexion locale indisponible';

  @override
  String get ui9620257b =>
      'Choisissez un appareil à proximité sur le même Wi-Fi ou point d’accès, ou choisissez Internet.';

  @override
  String ui6e664a47(String p0) {
    return 'Aucun utilisateur trouvé avec l’e-mail $p0';
  }

  @override
  String get ui567eaecc => 'Transfert refusé par le destinataire.';

  @override
  String get ui5717ee8e =>
      'La demande acceptée n’indique pas d’appareil cible.';

  @override
  String get ui28765aea => 'Aucune réponse du destinataire.';

  @override
  String get uie1be7ddb => 'Les dossiers ne sont pas pris en charge ici';

  @override
  String get uia55cd584 =>
      'La sélection de dossiers est disponible dans les versions mobile et ordinateur.';

  @override
  String get ui52b8bfaa => 'Le dossier est vide';

  @override
  String get uiaa3f8ce0 =>
      'Choisissez un dossier contenant des fichiers à partager.';

  @override
  String get ui58742b43 => 'Dossier ajouté';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 fichiers ajoutés depuis $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 fichiers en double ignorés';
  }

  @override
  String get ui835808fb => 'Transfert démarré';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 fichiers en file d’attente pour $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'Connectez les deux appareils au même Wi-Fi ou point d’accès, ou choisissez Internet.';

  @override
  String get uibdb86db1 => 'Choisissez d’abord des fichiers';

  @override
  String get ui1d90bf8e =>
      'Choisissez un ou plusieurs fichiers avant de sélectionner une destination.';

  @override
  String get ui894da8a3 => 'Vous devez être connecté pour envoyer des fichiers';

  @override
  String get uiee3b7825 => 'Le renvoi récent n’est pas disponible ici';

  @override
  String get ui7898aac4 =>
      'Utilisez le sélecteur habituel pour choisir des fichiers dans le navigateur.';

  @override
  String get uie6036a04 => 'Le dernier fichier n’est plus disponible';

  @override
  String ui4757389d(String p0) {
    return 'Choisissez un autre fichier à envoyer à $p0.';
  }

  @override
  String get uie70470ef =>
      'Choisissez un appareil sur le même Wi-Fi ou point d’accès, ou utilisez Internet.';

  @override
  String get ui8aca607b => 'Accepté sur cet appareil.';

  @override
  String get uid365c52f => 'En attente de connexion…';

  @override
  String get uia83cf3e4 => 'Connexion requise';

  @override
  String get uifc27d663 =>
      'Veuillez vous connecter avant d’envoyer des fichiers.';

  @override
  String get ui141b4d41 => 'Vérifiez d’abord votre e-mail';

  @override
  String get ui82ed0536 =>
      'Consultez votre boîte de réception, vérifiez votre compte, puis réessayez.';

  @override
  String get uic66ecba3 =>
      'Évincé : nombre maximal de transferts à distance actifs atteint.';

  @override
  String get ui9710b1e6 => 'Transfert évincé';

  @override
  String ui222d636a(String p0) {
    return 'Limite de $p0 transferts à distance actifs atteinte. Le transfert le plus ancien a été annulé.';
  }

  @override
  String get uia20e7220 => 'Demande de fichier entrante';

  @override
  String get ui9396bdf6 => 'Enregistrement dans le dossier choisi.';

  @override
  String uif03a7352(String p0) {
    return 'Cela arrêtera $p0 et supprimera la connexion en cours.';
  }

  @override
  String get ui7a1a59cc => 'Envoyer à';

  @override
  String get ui792e2160 =>
      'Choisissez un destinataire, puis sélectionnez les fichiers.';

  @override
  String ui31d6d95d(String p0) {
    return 'Choisissez un destinataire pour $p0.';
  }

  @override
  String get uic627bfbe => 'Changer de fichiers';

  @override
  String get ui95bc003f => 'Rechercher des destinataires';

  @override
  String get ui301a1bca => 'À proximité';

  @override
  String get ui17b9f9c => 'Mes appareils';

  @override
  String get ui2db80312 => 'Réception Wi-Fi directe indisponible';

  @override
  String get uif71092f2 =>
      'Cet appareil n’a pas pu démarrer son serveur de transfert local : les autres appareils ne peuvent pas lui envoyer de fichiers directement par Wi-Fi. Les transferts par Internet fonctionnent toujours.';

  @override
  String get uid740be84 => 'Itinéraire : socket LAN';

  @override
  String get ui44cad7a6 => 'Enregistré sur cet appareil via LAN.';

  @override
  String get uif9663874 => 'Ignoré car le fichier existe déjà.';

  @override
  String get ui2b5d3fd5 => 'Enregistré sur l’appareil destinataire via LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'Échec du transfert LAN : $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Itinéraire : socket LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Itinéraire : socket LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Itinéraire : À proximité natif';

  @override
  String get ui5e6f1bf1 => 'Enregistré sur cet appareil via À proximité natif.';

  @override
  String get ui2a951d42 => 'Fichier à proximité entrant';

  @override
  String get ui48eddaf4 =>
      'Le destinataire a refusé le transfert À proximité natif.';

  @override
  String get ui69cd4420 => 'Reconnectez-vous pour utiliser À proximité.';

  @override
  String get ui54878ff8 =>
      'À proximité nécessite que cet appareil termine son enregistrement.';

  @override
  String get uif36a7f67 =>
      'À proximité n’a pas pu démarrer. Veuillez réessayer.';

  @override
  String uic06fb671(String p0) {
    return 'Visible à proximité pendant $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'À proximité n’a pas pu démarrer. $p0';
  }

  @override
  String get uif0447a17 =>
      'Connectez-vous au même Wi-Fi ou point d’accès pour utiliser le partage local.';

  @override
  String get uic52d5021 => 'À proximité est prêt.';

  @override
  String get ui3b79aa8 => 'Annulé par le destinataire.';

  @override
  String get ui1a22b397 =>
      'Touchez Réessayer pour continuer sur le même réseau local.';

  @override
  String get ui584b2813 => 'Vérifier l’appareil à proximité';

  @override
  String get uie526e4a9 => 'Le code correspond';

  @override
  String get uiaef49b77 => 'Session À proximité expirée';

  @override
  String get ui1172895a => 'Ouvrez le partage À proximité et réessayez.';

  @override
  String get uibff05de0 => 'À proximité indisponible';

  @override
  String get ui7dd1497a => 'Le transfert À proximité a été refusé';

  @override
  String get uic48aaa77 => 'Annuler le transfert ?';

  @override
  String get ui76e862a => 'Continuer';

  @override
  String get ui8f6e8163 => 'Échec du transfert';

  @override
  String get ui8e848f3 =>
      'Le fichier sélectionné n’a pas pu être lu dans cette session.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Direct';

  @override
  String get uibeea5c62 => 'Relais';

  @override
  String get uic0cc603d => 'Équilibré';

  @override
  String get uie7f50dc1 => 'Optimisé LAN';

  @override
  String get ui55e92233 => 'Optimisé relais';

  @override
  String get uibecb56cc =>
      'Examinez le transfert sur cet appareil pour continuer.';

  @override
  String get ui8061cac0 => 'Transfert entrant';

  @override
  String ui66888157(String p0) {
    return '$p0 est prêt à être examiné.';
  }

  @override
  String get uieaf9dad1 => 'Connexions directes uniquement';

  @override
  String get uia966d0f0 =>
      'Les serveurs relais sont injoignables pour le moment. Les transferts utiliseront des connexions directes et pourraient échouer sur les réseaux restrictifs.';

  @override
  String uid66e00f2(String p0) {
    return 'Action requise : examinez $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 veut vous envoyer un fichier';
  }

  @override
  String get ui7f9bd4c => 'Impossible de recevoir ce fichier';

  @override
  String get uia62c1875 => 'Impossible d’envoyer ce fichier';

  @override
  String get uia4392345 => 'Réception';

  @override
  String get ui83fd00e9 => 'Envoi';

  @override
  String get uie84a8faf => 'Livré';

  @override
  String get uiffb5b7dd => 'En attente de l’enregistrement par le destinataire';

  @override
  String get ui4d2c3701 =>
      'Vous prévient quand quelqu’un veut vous envoyer des fichiers';

  @override
  String get ui5be345b4 =>
      'Affiche les fichiers pendant leur envoi ou leur réception';

  @override
  String get ui1d2c3b8b => 'Transferts terminés';

  @override
  String get uif92c11a3 =>
      'Vous prévient quand un transfert se termine ou échoue';

  @override
  String get uiae17e2d0 => 'Suivi des transferts en direct';

  @override
  String get ui9d70a4 =>
      'Affiche les transferts en cours en direct dans la barre d’état';

  @override
  String get ui4f5a851d => 'Transferts en arrière-plan';

  @override
  String get ui8cc7feb0 =>
      'Poursuit les transferts quand Zap est en arrière-plan';

  @override
  String get ui682e977 => 'Autres mises à jour';

  @override
  String get uid5e1cfac => 'Autres notifications de Zap';

  @override
  String get ui3ecdc898 => 'Transfert en cours';

  @override
  String get uid63ab2d5 => 'Votre transfert se poursuit en arrière-plan';

  @override
  String get ui9ddc09b => 'Enregistré sur cet appareil';

  @override
  String get uib3eed218 => 'Enregistré sur l’appareil destinataire';

  @override
  String get ui7d00138b => 'Transfert actif sur cet appareil';

  @override
  String get uie51a102 => 'Transfert actif vers le destinataire';

  @override
  String get ui8877d311 => 'Ouvrez Zap pour voir cette mise à jour';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 veut vous envoyer « $p1 »';
  }

  @override
  String get ui2ac7a3f9 => 'Préparation de la réception';

  @override
  String get uif74cf0e => 'Préparation du transfert';

  @override
  String get uic9854ac => 'Transfert refusé';

  @override
  String get uidb2a1cea => 'Échec de l’acceptation du transfert';

  @override
  String get uif7b0257e => 'Échec du refus du transfert';

  @override
  String get ui4f748fdf => 'Demande de transfert';

  @override
  String get ui183bdd3 => 'Ouvrez Zap pour finir d’accepter ce transfert.';

  @override
  String get ui85d95242 => 'Ouvrez Zap pour finir de refuser cette demande.';

  @override
  String get uicc29904e =>
      'Impossible d’ouvrir l’app à temps. Essayez de partager à nouveau.';

  @override
  String get uic5e1f8b =>
      'Wi-Fi direct indisponible : utilisation de l’itinéraire Internet';

  @override
  String get ui126befb6 => 'Auto';

  @override
  String get ui8570d5 => 'Forcer direct';

  @override
  String get uid8ab261d => 'Forcer relais';

  @override
  String get ui7a9b0017 => 'Garder les deux';

  @override
  String get ui60d134c0 => 'Remplacer l’existant';

  @override
  String get ui75072687 => 'Ignorer le doublon';

  @override
  String get ui3d54363b => 'Connexion authentifiée prête.';

  @override
  String get uie030dc74 => 'Délai du test dépassé.';

  @override
  String get ui9dd9ee2a => 'L’envoi LAN a échoué après le début du transfert';

  @override
  String get ui28b223a8 => 'Local';

  @override
  String get uida0f373 => 'À distance';

  @override
  String get ui96668938 =>
      'Privilégie une connexion locale, sinon passe par Internet.';

  @override
  String get ui328845a1 =>
      'Utilisez le même Wi-Fi ou point d’accès. Pas de repli sur Internet.';

  @override
  String get ui2ea7ce3d =>
      'Utilisez une connexion Internet pour joindre un autre appareil.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'Échec de l’envoi de « $p0 » à $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'Échec de la réception de « $p0 » depuis $p1';
  }

  @override
  String get ui3352afdc => 'En attente';

  @override
  String get ui383a8dc6 => 'En attente d’acceptation';

  @override
  String get ui41d09a60 => 'Accepté';

  @override
  String get ui30e84ec7 => 'Connexion';

  @override
  String get uiabc58ffc => 'Transfert en cours';

  @override
  String get uif47b555d => 'Récupération';

  @override
  String get uiec88aab2 => 'Terminé';

  @override
  String get ui5579c3d4 => 'Échec';

  @override
  String get uia62b09bc => 'Annulé';

  @override
  String get ui478d190e => 'Non vérifié';

  @override
  String get uic89721e5 => 'Vérifié';

  @override
  String get uicfc2598b => 'Échec de la vérification';

  @override
  String get uife5bd142 => 'Vérification ignorée';

  @override
  String get uif7f62b49 => 'Plus tard';

  @override
  String get ui8614a9ee => 'Activer';

  @override
  String get ui2e823442 => 'Recevoir';

  @override
  String get uic4e23f84 => 'Afficher le QR code';

  @override
  String get ui3bc0e3b7 => 'Scanner pour se connecter';

  @override
  String get ui3dd0a1d9 =>
      'Choisissez un fichier, puis envoyez-le vers un autre appareil de votre compte.';

  @override
  String get uie13c6bd0 =>
      'Scannez d’abord, puis choisissez les fichiers seulement une fois un appareil trouvé.';

  @override
  String get uic0a8e29e =>
      'Choisissez un fichier, puis envoyez-le à l’un de vos contacts.';

  @override
  String get ui2fce5efe =>
      'Laissez vos propres appareils scanner et se connecter rapidement.';

  @override
  String get ui90344cd2 => 'Réception à proximité arrêtée';

  @override
  String get uib3e104e6 =>
      'Cet appareil n’est plus visible sur le réseau local.';

  @override
  String get uid9b1545a => 'Réception à proximité activée';

  @override
  String get uidb25d2e4 =>
      'Cet appareil est visible sur le même réseau local pendant 15 minutes.';

  @override
  String get ui37c9f0fa => 'Utiliser Internet';

  @override
  String get ui6a7bbb34 => 'Ajouter un ami';

  @override
  String get uiaff0c27f => 'Options de connexion';

  @override
  String get uiafa6c0a3 => 'Rechercher à nouveau';

  @override
  String get uib46dd872 => 'Impossible d’afficher un aperçu de ce contenu.';

  @override
  String get ui658f3664 => 'Copier';

  @override
  String get ui173a8def => 'Ouvrir le lien';

  @override
  String get ui1ecc4ef9 => 'Impossible d’ouvrir ce lien.';

  @override
  String get ui6d2a6275 =>
      'Votre brouillon actuel sera remplacé par ce texte ou ce lien.';

  @override
  String get uiff76963e =>
      'Impossible de préparer ce contenu. Veuillez réessayer.';

  @override
  String get ui8cffd9d1 => 'Texte ou lien HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'Choisir le destinataire';

  @override
  String get ui98bfff6f => 'Préparation';

  @override
  String get uic9450e48 => 'En attente';

  @override
  String get ui299ee3d4 => 'Vérification';

  @override
  String get uied8ccc73 => 'Préparation du canal sécurisé';

  @override
  String get ui4a737cc6 => 'En attente de la confirmation de l’autre appareil';

  @override
  String get uib0a79728 => 'Transfert des fichiers en cours';

  @override
  String get uic9bf778 => 'Contrôle d’intégrité en cours';

  @override
  String get ui6dc68a8b => 'Reçu disponible dans l’Historique';

  @override
  String get ui675d458e => 'Réessayez via les boutons d’action';

  @override
  String get ui5207cfce => 'Reprenez ou renvoyez depuis l’Historique';

  @override
  String get ui59ec076 => 'Une mise à jour est nécessaire pour continuer.';

  @override
  String get ui5edca568 => 'L’app est à jour.';

  @override
  String get ui40c424d6 =>
      'L’état de mise à jour de l’app n’est pas encore chargé.';

  @override
  String get ui27b05f68 => 'Recherche de mises à jour';

  @override
  String get ui825b7695 => 'Mise à jour requise';

  @override
  String get uibbbbda26 => 'Redémarrer pour mettre à jour';

  @override
  String get ui676409df => 'Mise à jour disponible';

  @override
  String get ui889579c => 'Impossible de lancer la mise à jour';

  @override
  String uib883fc60(String p0) {
    return 'Échec de la fonction cloud (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'L’opération a expiré. Vérifiez la connexion et réessayez.';

  @override
  String get uia7c8539 => 'Réseau indisponible. Reconnectez-vous et réessayez.';

  @override
  String get ui20fb27c9 =>
      'Échec de l’accès au stockage. Vérifiez la disponibilité du fichier et les autorisations.';

  @override
  String get ui79280c61 =>
      'Une autorisation est requise pour continuer. Modifiez les paramètres d’accès.';

  @override
  String get ui7fc42596 =>
      'Le service est temporairement indisponible. Réessayez sous peu.';

  @override
  String get ui73a78f5c =>
      'Accès refusé. Vérifiez les autorisations du compte et réessayez.';

  @override
  String get ui4877bc61 =>
      'L’authentification a expiré. Reconnectez-vous et réessayez.';

  @override
  String get uib61a81f9 =>
      'Impossible de joindre le service. Vérifiez la connexion et réessayez.';

  @override
  String get uibaf32f26 =>
      'Le service est actuellement indisponible. Réessayez dans un instant.';

  @override
  String get uib3e407d5 =>
      'Problème réseau détecté. Vérifiez la connexion et réessayez.';

  @override
  String get ui6a8b7280 =>
      'Le service est indisponible pour le moment. Réessayez sous peu.';

  @override
  String get ui4670fe76 =>
      'Saisie non valide ou données non prises en charge. Vérifiez et réessayez.';

  @override
  String get uif7eb6dc4 => 'Délai dépassé';

  @override
  String get uiddf203fe =>
      'Les mises à jour ne sont pas disponibles dans cette version.';

  @override
  String get ui23ca2c1c =>
      'Utilisez une version de production Shorebird pour tester les mises à jour dans l’app.';

  @override
  String get uia96577a4 => 'L’app est déjà à jour.';

  @override
  String get uib37ba663 => 'Mise à jour disponible.';

  @override
  String get ui2ea337a6 =>
      'Shorebird n’expose pas encore la taille du correctif ni la progression du téléchargement.';

  @override
  String get ui429ca228 => 'Mise à jour téléchargée.';

  @override
  String ui4f0090fc(String p0) {
    return 'Le correctif $p0 est prêt et sera appliqué après le redémarrage.';
  }

  @override
  String get uia7fb6121 =>
      'Redémarrez l’app pour appliquer le correctif téléchargé.';

  @override
  String get uibe6379ec =>
      'Une mise à jour téléchargée attend d’être appliquée.';

  @override
  String uidd414563(String p0) {
    return 'Le correctif $p0 est prêt. Redémarrez l’app pour terminer la mise à jour.';
  }

  @override
  String get ui2aebbf4 => 'Redémarrez l’app pour terminer la mise à jour.';

  @override
  String get ui910d6c54 => 'Trace de la pile :';

  @override
  String get uicb4844e6 => 'Refuser';

  @override
  String get ui744f18ca => 'Accepter la sélection';

  @override
  String uia8ce5bdf(String p0) {
    return 'Espace libre : $p0';
  }

  @override
  String get ui539307de => 'Téléchargements';

  @override
  String get uif8f3c436 => 'Autres fichiers';

  @override
  String get ui6749c5ea => 'Saisissez du texte ou un lien.';

  @override
  String get ui403528f5 => 'Le texte doit faire 64 Kio ou moins.';

  @override
  String get uibafcdd26 => 'Saisissez un lien HTTP ou HTTPS valide.';

  @override
  String get ui93a27e55 => 'Échec de la réinitialisation';

  @override
  String get ui743c7de0 => 'Veuillez réessayer.';

  @override
  String get uib62966b7 => 'Échec de la connexion';

  @override
  String get uibb5088ab => 'Échec du renvoi';

  @override
  String get ui5a5fd5d => 'Réessayez bientôt.';

  @override
  String get ui6dc44571 => 'Échec de l’actualisation';

  @override
  String get uicd97d886 => 'Échec de l’inscription';

  @override
  String get uia57007d7 => 'Impossible de mettre à jour le nom';

  @override
  String get uia636709e => 'Impossible d’envoyer les journaux';

  @override
  String get uiddf4f36b => 'Vérifiez l’accès au stockage et réessayez.';

  @override
  String get ui68939bad => 'Impossible d’effacer les journaux';

  @override
  String get ui96b112a1 => 'Impossible de mettre à jour les paramètres';

  @override
  String get uif74b459a => 'Impossible de débloquer l’utilisateur';

  @override
  String get ui433d7a46 => 'Impossible d’accepter la demande de transfert.';

  @override
  String get uidab04c8e => 'Essayez d’annuler à nouveau.';

  @override
  String get ui111d6118 => 'Échec de l’effacement de l’historique';

  @override
  String get uid85891e0 => 'Impossible de retirer l’élément';

  @override
  String get ui37b532df => 'Impossible de préparer le renvoi';

  @override
  String get ui659e4021 =>
      'Vérifiez la disponibilité des fichiers et réessayez.';

  @override
  String get ui9a1e579f => 'Échec du transfert à distance';

  @override
  String get ui43abdc9 =>
      'Vérifiez la connexion et la disponibilité de la destination, puis réessayez.';

  @override
  String get ui4593fae8 => 'Impossible de trouver l’utilisateur';

  @override
  String get ui6631dde3 => 'Vérifiez l’e-mail et la connexion, puis réessayez.';

  @override
  String get ui91d68789 => 'Échec de la sélection des fichiers';

  @override
  String get ui2194336e => 'Vérifiez l’accès au stockage et réessayez.';

  @override
  String get ui939972b6 => 'Échec de la sélection du dossier';

  @override
  String get uif99572e0 =>
      'Vérifiez les autorisations d’accès au dossier et réessayez.';

  @override
  String get ui6e13cbcb => 'Vérifiez la connexion et réessayez l’envoi.';

  @override
  String get uiff9fd14e =>
      'Vérifiez la disponibilité du destinataire et réessayez.';

  @override
  String get ui5f8d9a4a =>
      'Le transfert À proximité n’a pas pu démarrer. Réessayez.';

  @override
  String get uia79b77ff =>
      'Impossible de joindre l’appareil cible. Réessayez dans un instant.';

  @override
  String get ui55c5943a => 'Échec du transfert À proximité';

  @override
  String get uiebb598e8 =>
      'Vérifiez que les deux appareils sont sur le même réseau et réessayez.';

  @override
  String get ui5dd76094 =>
      'Une erreur inattendue s’est produite. L’équipe a été prévenue.';

  @override
  String get ui14515e31 => 'Appareil inconnu';

  @override
  String get uicc810ae4 => 'Partager le lien copié';

  @override
  String get ui27e1123 => 'Partager le texte copié';

  @override
  String get ui4b0fd830 => 'Touchez × pour ignorer';

  @override
  String get uibbd12f21 => 'Partage direct d’appareil à appareil';

  @override
  String get uib71d4612 =>
      'Sélectionnez des photos, vidéos ou dossiers à envoyer directement à des appareils à proximité ou à des amis.';

  @override
  String get uicb7a044f => 'Visible par les amis';

  @override
  String get uidbaec539 => 'Invisible : touchez pour devenir visible';

  @override
  String get uia9789e95 => 'Mise à jour de Zap';

  @override
  String get ui642d8934 => 'Vérification des mises à jour';

  @override
  String get uiedd06259 => 'Version indisponible';

  @override
  String ui1609c444(String p0) {
    return 'Version actuelle : $p0';
  }

  @override
  String get ui6f2c7466 => 'En continuant, vous acceptez notre';

  @override
  String get ui2526541f => 'Politique de confidentialité';

  @override
  String get uid63843d4 => 'Transférez à la vitesse de la lumière';

  @override
  String get uic47c37c8 => 'Hors ligne';

  @override
  String get uid0efcbee => 'Tout accepter';

  @override
  String get ui60937e5e => 'Tout refuser';

  @override
  String get uiccc53ed6 => 'Retirer des favoris';

  @override
  String get ui7c6c19ed => 'Favori';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · En attente';
  }

  @override
  String get uic197c7e2 => 'Passer';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Prêt à recevoir';

  @override
  String get uif3e05a2c => 'Pixel 9 d’Alex';

  @override
  String get ui5f1c1daf => 'Même réseau Wi-Fi';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 fichiers · 4,8 Go';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 Go';

  @override
  String get uie427b7c => 'Vérifié de bout en bout';

  @override
  String get ui959e38be => 'Code de sécurité :';

  @override
  String get uic02ae80 =>
      'Les transferts ne quittent jamais votre réseau local';

  @override
  String get ui694c5671 => '58 Mo/s';

  @override
  String get uibdaa9426 => '3,2 Go sur 4,5 Go';

  @override
  String get uife5eef91 => '18 s restantes';

  @override
  String get uia143683f =>
      'Cette action supprime définitivement votre compte, votre profil et les métadonnées de vos transferts. Saisissez DELETE pour débloquer l’action finale.';

  @override
  String get ui819f3fe => 'Vos données';

  @override
  String get uib307f160 =>
      'Générez une archive contenant les paramètres de votre compte et les statistiques de métadonnées de transferts.';

  @override
  String uic748bef3(String p0) {
    return 'Dernière demande : $p0';
  }

  @override
  String get uib10d4f4e =>
      'Une fois votre compte supprimé, il n’y a pas de retour en arrière.';

  @override
  String get uia620b366 => 'Des questions ou des demandes de données ?';

  @override
  String get ui3d2097b4 => 'Première configuration';

  @override
  String get ui32e60e16 => 'Je terminerai plus tard';

  @override
  String get uib281961f => 'D’autres choses à essayer';

  @override
  String get ui603ef3f7 => 'Activité et stockage';

  @override
  String get ui6a180d15 => 'Gérer les fichiers';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap a transféré $p0 en $p1 transferts.';
  }

  @override
  String get ui7ca39490 => 'Tous les systèmes sont actifs';

  @override
  String get ui77006e3e => 'Configuration du système';

  @override
  String get ui884edc85 =>
      'Vous êtes prêt à envoyer et recevoir des fichiers instantanément.';

  @override
  String get ui72bb6e29 =>
      'Accordez les autorisations requises ci-dessous pour activer le partage à proximité.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 sur $p1 configurés';
  }

  @override
  String get ui7da450dc =>
      'Choisissez comment Zap achemine votre connexion et configurez des serveurs STUN/TURN personnalisés.';

  @override
  String get uie352a53a => 'Réduire dans la barre d’état';

  @override
  String get uief198661 => 'Quitter l’app';

  @override
  String get uib4bb78d9 => 'Choisir un avatar';

  @override
  String get ui6e3c0713 => 'Choisir une couleur de fond';

  @override
  String get uif9528907 =>
      'Gérez l’autorisation système indépendamment des trois catégories d’alertes ci-dessous.';

  @override
  String get ui97c1cc57 =>
      'Les notifications système sont actuellement bloquées : ces préférences s’appliqueront dès que l’autorisation sera rétablie.';

  @override
  String get ui83fd046f => 'Visibilité dans la recherche par e-mail';

  @override
  String get ui1fc1a882 => 'Personnes bloquées';

  @override
  String get ui4a4ae4ba => 'Personne n’est bloqué pour le moment.';

  @override
  String get uic2c76cb1 => 'Modifier';

  @override
  String get ui138f40b0 => 'Parcourir les fichiers';

  @override
  String get ui43efba47 =>
      'Choisissez des photos, vidéos, documents ou archives';

  @override
  String get uif4acc73a => 'Prêt pour le choix de la destination';

  @override
  String get ui74a0ae7 => 'Préparez votre file d’envoi';

  @override
  String uid7a29917(String p0) {
    return '$p0 fichiers n’ont pas de chemin. Retirez-les ou remplacez-les avant d’envoyer.';
  }

  @override
  String get ui13d0aec => '0 fichier · 0 Ko';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 prêts | $p1';
  }

  @override
  String get ui3bef723f => 'Aucun détail disponible';

  @override
  String get ui72a02209 => 'Aucun fichier multimédia trouvé';

  @override
  String get ui927aaf9a => 'Échec de la lecture de la vidéo';

  @override
  String get uibcade02b => 'Statistiques';

  @override
  String ui3826ddde(String p0) {
    return '$p0 sélectionnés';
  }

  @override
  String get ui2124c3c5 => 'Volume sur 7 jours';

  @override
  String uidfa4f7c7(String p0) {
    return 'Max : $p0';
  }

  @override
  String get uibba2a3f0 => 'Afficher';

  @override
  String get uiade3b28d => 'Supprimer le fichier et l’historique';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 fichier';
  }

  @override
  String get ui8300979f => 'Résumé du lot';

  @override
  String get uiee83229e => 'Résumé du transfert';

  @override
  String get uic5f11e28 => 'Transfert réussi';

  @override
  String get ui1b927d2 => 'Envoyé à :';

  @override
  String get ui72ad2498 => 'Reçu de :';

  @override
  String get uib4a5eeab => 'Scan par appareil photo indisponible';

  @override
  String get ui4bc33d06 =>
      'Saisissez le code de connexion affiché sur l’autre appareil pour l’associer et envoyer vos fichiers.';

  @override
  String get ui21350d43 => 'Connexion établie';

  @override
  String get uicba1427f => 'Scan du QR de connexion…';

  @override
  String get uid781bc61 => 'Impossible d’afficher votre code pour l’instant';

  @override
  String get ui9391d555 =>
      'Finalisation de la configuration de cet appareil. Réessayez dans un instant.';

  @override
  String get ui90a7e9cd =>
      'Connectez-vous à Zap pour que les appareils à proximité puissent vérifier que c’est bien vous.';

  @override
  String ui7d564449(String p0) {
    return 'Appareil : $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Utilisateur : $p0';
  }

  @override
  String get uifd349395 =>
      'Aucun appareil à proximité disponible pour le moment';

  @override
  String get ui5808e843 => 'À proximité en local';

  @override
  String get ui5c29b1fb => 'Aucun ami trouvé';

  @override
  String ui1cae4d3b(String p0) {
    return 'Accepté automatiquement de $p0 : le transfert démarre';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Comparez ce code avec $p0 avant d’envoyer.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Demandez à $p0 de confirmer ce code avant de recevoir des fichiers.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'Arrêter $p0 maintenant ? Les données partielles seront supprimées et le transfert ne reprendra pas.';
  }

  @override
  String get uif174705b => 'Activer les mises à jour dans la barre d’état';

  @override
  String get ui1d350ed9 =>
      'Suivez la progression des transferts en temps réel dans la puce de la barre d’état et les notifications en cours.';

  @override
  String get ui4da23db0 => 'Choisissez un destinataire, puis les fichiers';

  @override
  String get uib7833b1d =>
      'Choisissez d’abord les fichiers, puis où les envoyer.';

  @override
  String get ui5ba40b6c =>
      'Choisissez comment les autres appareils doivent envoyer des fichiers à cet appareil.';

  @override
  String get ui9a76fea7 => 'Transferts actifs';

  @override
  String get ui4e66f4c5 => 'Aucun destinataire disponible';

  @override
  String get ui18f82bd3 =>
      'Connectez les deux appareils au même Wi-Fi ou point d’accès et ouvrez Zap. Le mode local ne se rabat pas sur Internet.';

  @override
  String get uid3ffc33f =>
      'Connectez les deux appareils à Internet et ouvrez Zap. Ajoutez un ami ou scannez son QR code pour vous connecter.';

  @override
  String get ui76d1b7d7 =>
      'Ouvrez Zap sur un autre appareil. Utilisez le même Wi-Fi pour une connexion locale, ou ajoutez un ami pour envoyer via Internet.';

  @override
  String get ui8fd4cc07 => 'Activité récente';

  @override
  String get uia475d9f3 => 'Tout voir';

  @override
  String get ui1b4eb2a => 'Automatique (recommandé)';

  @override
  String get ui3e142d5e => 'Texte';

  @override
  String get ui8e08e589 => 'Lien';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Fichier $p0 sur $p1';
  }

  @override
  String get uide98eb3e => 'Impossible d\'afficher cet écran :';

  @override
  String get uif1c67ab1 => 'Enregistrer dans';

  @override
  String get uief87c8fb => 'Si un fichier existe déjà';

  @override
  String get uic6e4fcbf =>
      'Les prochaines demandes utiliseront votre dossier enregistré et votre règle pour les doublons.';

  @override
  String ui3f51462b(String p0) {
    return 'Taille sélectionnée : $p0';
  }

  @override
  String get ui823681e8 => 'Fichiers à recevoir';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 sélectionnés';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 fichiers · $p1';
  }

  @override
  String get ui52f50eae => 'Accueil';

  @override
  String get ui6de87ae9 => 'Faible';

  @override
  String get ui82fa0d53 => 'Moyen';

  @override
  String get ui7a8c7df8 => 'Bon';

  @override
  String get uidad409a => 'Fort';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Thème clair parchemin chaleureux';

  @override
  String get ui55e3ba2f => 'Thème sombre anthracite profond';

  @override
  String get uif6fe6860 => 'Noir OLED pur';

  @override
  String get ui6a4179d8 => 'Aucune autorisation supplémentaire requise';

  @override
  String get ui3966b4e5 =>
      'Cet appareil peut afficher les alertes Zap sans demande de notification séparée.';

  @override
  String get ui59a6ebea => 'Notifications activées';

  @override
  String get uiab0ffc47 =>
      'Les alertes de transfert sont activées sur cet appareil.';

  @override
  String get uibdb15edc => 'Notifications désactivées';

  @override
  String get ui81aead6b =>
      'Activez-les pour recevoir les demandes de transfert et les alertes de progression.';

  @override
  String get ui3fe0ca70 => 'Bloquées dans les paramètres système';

  @override
  String get uiea76c8ab =>
      'Ouvrez les paramètres système pour réactiver les notifications.';

  @override
  String get ui79d04770 => 'Voir l’historique';

  @override
  String get ui4e4885ac => 'Voir le reçu';

  @override
  String get ui5353e207 => 'Transfert Zap';

  @override
  String get uid48ce16f => 'Préparation de la réception…';

  @override
  String get uid6a53243 => 'Action requise sur cet appareil';

  @override
  String get ui67dde974 => 'Demande entrante';

  @override
  String get ui444dd63a => 'Préparation de l’envoi';

  @override
  String get ui349f4172 => 'Transfert sortant';

  @override
  String get uie6cbf045 => 'Connexion à l’expéditeur';

  @override
  String get ui980aa8d3 => 'Connexion au destinataire';

  @override
  String get ui1c282c33 => 'Accepté. En attente de l’expéditeur';

  @override
  String get ui92a54e06 => 'En attente d’approbation';

  @override
  String get ui38be57e4 => 'Réception sur cet appareil';

  @override
  String get ui5d93a339 => 'Envoi au destinataire';

  @override
  String get ui6e0a640c => 'Reprise de la réception';

  @override
  String get uif4f6d601 => 'Reprise de l’envoi';

  @override
  String get uid285f18e => 'Enregistrement sur cet appareil';

  @override
  String get uia613a292 =>
      'En attente de la confirmation d’enregistrement du destinataire';

  @override
  String get ui652ef2f5 => 'Finalisation de la réception';

  @override
  String get ui4a9494b6 => 'Finalisation de l’envoi';

  @override
  String get ui699ef19 => 'Transfert terminé';

  @override
  String get ui36df4431 => 'Fichier existant conservé sur cet appareil';

  @override
  String get ui3bd2fc46 => 'Le destinataire a conservé le fichier existant';

  @override
  String get uia5d944ca => 'Transfert ignoré';

  @override
  String get uia16b60bf => 'Enregistrement impossible sur cet appareil';

  @override
  String get ui1cd10190 => 'Le destinataire n’a pas pu enregistrer le fichier';

  @override
  String get ui5290260f => 'Transfert arrêté';

  @override
  String get uid95075eb => 'Mise à jour du transfert';

  @override
  String get ui9e437c74 => 'En file d’attente';

  @override
  String get ui86e0e3ee => 'Finalisation';

  @override
  String get uiSidebarExpand => 'Déplier la barre latérale';

  @override
  String get uiSidebarCollapse => 'Replier la barre latérale';

  @override
  String get uiManageSavedDevice => 'Gérer l’appareil enregistré';

  @override
  String get uiRemoveSavedDevice => 'Retirer l’appareil enregistré';

  @override
  String uiQueuePosition(String p0) {
    return 'File n° $p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'Mode de connexion';

  @override
  String get ui4b91d34b => 'Utiliser Internet à la place';

  @override
  String get uic5f1f3fb => 'À proximité si possible, sinon via Internet.';

  @override
  String get ui982b5338 =>
      'Même Wi-Fi ou point d’accès uniquement. Pas besoin d’Internet.';

  @override
  String get ui1b5b590f =>
      'Fonctionne partout où les deux appareils sont en ligne.';

  @override
  String get uie99bd022 => 'Recherche d’appareils…';

  @override
  String get uie3f24339 =>
      'Ouvrez Zap sur votre autre appareil ou ajoutez un ami.';

  @override
  String get uife31b3f8 =>
      'Ouvrez Zap sur un appareil du même Wi-Fi ou point d’accès.';

  @override
  String get ui13820c38 =>
      'Ajoutez un ami ou scannez son QR code pour vous connecter.';

  @override
  String get uifd8a0849 => 'Tout ce que vous envoyez ou recevez apparaît ici.';

  @override
  String uif61870e7(String p0) {
    return '$p0 transferts en cours';
  }

  @override
  String get ui502b7d7a => 'Gardez Zap ouvert jusqu’à la fin';

  @override
  String get ui1aed6aaa =>
      'iOS met les transferts en pause environ 30 secondes après que vous quittez l’app.';

  @override
  String get ui5d0f1e01 => 'Déposez des fichiers pour les envoyer';

  @override
  String get ui32d7a557 => 'Ignoré';

  @override
  String get uif050c067 => 'Refusé';

  @override
  String get uid29421ef => 'Aucun résultat';

  @override
  String get uic7dd223e =>
      'Rien ne correspond à votre recherche ou à vos filtres.';

  @override
  String get ui240d53c9 => 'Effacer les filtres';

  @override
  String get ui4c107cc7 => 'Recherche dans les transferts plus anciens…';

  @override
  String get uie7c0775e => 'Aujourd’hui';

  @override
  String get ui93ae68c7 => 'Hier';

  @override
  String get uif0a1b2c3 => 'Choisir un dossier à partager';

  @override
  String ui3c9d5e71(String p0) {
    return '$p0 élément(s) illisible(s) ignoré(s)';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Analyse du dossier… $p0 fichiers';
  }

  @override
  String get uid4e6f803 =>
      'Partagez avec vos appareils et vos amis via Internet.';

  @override
  String get uiSenderCancelled => 'L’expéditeur a annulé';

  @override
  String get uiChooseReceiveFolder =>
      'Choisissez où enregistrer les fichiers reçus';

  @override
  String get uiVerifyEmailPending =>
      'Pas encore vérifié. Ouvrez le lien de l’e-mail que nous avons envoyé, puis vérifiez à nouveau. Cela peut prendre une minute ; pensez aussi à regarder dans vos spams.';

  @override
  String get uiVerifyEmailWrongAddress => 'Mauvaise adresse ?';

  @override
  String get uiVerifyEmailUseDifferent => 'Utiliser une autre adresse e-mail';

  @override
  String get uiTransferSendingNow => 'Envoi…';

  @override
  String get uiTransferReceivingNow => 'Réception…';

  @override
  String get uiTransferSending => 'Envoi';

  @override
  String get uiTransferReceiving => 'Réception';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Environ $p0 restantes';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'À $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'De $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'En attente de l’expéditeur';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'En attente de l’envoi par $p0';
  }

  @override
  String get uiTransferFailedSendHint =>
      'La connexion a été coupée avant la fin de ce fichier. Vous pouvez le renvoyer depuis l’Historique.';

  @override
  String get uiTransferFailedReceiveHint =>
      'La connexion a été coupée avant la fin de ce fichier. Demandez à l’expéditeur de le renvoyer.';

  @override
  String get uiTargetNearbyDevice => 'Appareil à proximité';

  @override
  String get uiTargetOnYourNetwork => 'Sur votre réseau';

  @override
  String get uiTargetCloseBy => 'À proximité';

  @override
  String get uiTargetOpenZapOnDevice => 'Ouvrez Zap sur cet appareil';

  @override
  String get uiTargetOnYourWifi => 'Sur votre Wi-Fi';

  @override
  String get uiTargetNotFoundNearby => 'Pas encore trouvé à proximité';

  @override
  String get uiTargetOverInternet => 'Via Internet';

  @override
  String get uiTargetOfflineRequest =>
      'Hors ligne · une demande lui sera envoyée';

  @override
  String get uiTargetFriendFallback => 'Ami';

  @override
  String get uiTargetRoleMyDevice => 'Mon appareil';

  @override
  String get uiTargetAvailable => 'Disponible';

  @override
  String get uiModeAutoSummary =>
      'Connexion automatique : à proximité si possible, sinon via Internet.';

  @override
  String get uiHotspotHelpLink => 'Pas de Wi-Fi ? Utilisez un point d’accès';

  @override
  String get uiHotspotHelpTitle => 'Partager sans Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'Le point d’accès d’un téléphone peut servir de réseau. Zap envoie alors directement d’un appareil à l’autre.';

  @override
  String get uiHotspotStepTurnOn =>
      'Sur un téléphone, activez le point d’accès mobile dans les Paramètres.';

  @override
  String get uiHotspotStepJoin =>
      'Sur l’autre appareil, rejoignez le réseau Wi-Fi de ce point d’accès.';

  @override
  String get uiHotspotStepOpen =>
      'Ouvrez Zap sur les deux. L’autre appareil apparaît sous À proximité.';

  @override
  String get uiHotspotHelpNoData =>
      'Les fichiers envoyés ainsi n’utilisent pas de données mobiles.';

  @override
  String get uiHotspotHelpDone => 'Compris';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Personne ne correspond à « $p0 »';
  }

  @override
  String get uiFileCountOne => '1 fichier';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 fichiers';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 fichier en file d’attente pour $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 fichier ajouté depuis $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 fichier en double ignoré';

  @override
  String get uiMissingPathOne =>
      '1 fichier n’a pas de chemin. Retirez-le ou remplacez-le avant d’envoyer.';

  @override
  String get uiPickerNoOneYet => 'Personne à qui envoyer pour l’instant';

  @override
  String get uiSelectionDirectPicks => 'Fichiers choisis';

  @override
  String get uiSelectionRootFolder => 'Dossier principal';

  @override
  String get uiCancelAll => 'Tout annuler';

  @override
  String get uiCancelAllTitle => 'Annuler tous les transferts ?';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 transferts en cours seront arrêtés.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 sur $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Vos amis peuvent recevoir jusqu’à $p0 par envoi via Internet. Vos propres appareils acceptent davantage.';
  }

  @override
  String get uiDropToAddFiles => 'Déposez pour ajouter des fichiers';

  @override
  String get uiBrowseOrDropFiles =>
      'Déposez des fichiers ici ou choisissez des photos, vidéos, documents ou archives';

  @override
  String get uiUndo => 'Annuler';

  @override
  String get uiSelectionClearedOne => '1 fichier retiré de votre sélection';

  @override
  String uiSelectionClearedMany(String p0) {
    return '$p0 fichiers retirés de votre sélection';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 s';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 min';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 h';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 nouveaux';
  }

  @override
  String get uiSignOut => 'Se déconnecter';

  @override
  String get uiHandleRules =>
      'Les noms d\'utilisateur ne peuvent contenir que des lettres, des chiffres et des tirets bas (3 à 20 caractères)';

  @override
  String get uiHandleAvailable => 'Disponible';

  @override
  String get uiHandleTaken => 'Ce nom d\'utilisateur est déjà pris';

  @override
  String get uiHandleCheckFailed =>
      'Impossible de vérifier la disponibilité. Réessayez.';

  @override
  String get uiRestartApp => 'Redémarrer l\'app';

  @override
  String get uiZapUser => 'Utilisateur Zap';

  @override
  String get uiSetupFilesReady => 'Le sélecteur de fichiers est prêt.';

  @override
  String get uiSetupNoSetupNeeded => 'Aucune configuration requise';

  @override
  String get uiSetupCameraWeb =>
      'Votre navigateur demandera l\'accès à la caméra lors du scan.';

  @override
  String get uiSetupCameraReady => 'Déjà tout officiel !';

  @override
  String get uiSetupNearbyTitle => 'Partage à proximité';

  @override
  String get uiSetupNearbyReady =>
      'Zap peut trouver les téléphones autour de vous.';

  @override
  String get uiSetupNotificationsReady => 'Alertes de transfert activées !';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 s';
  }

  @override
  String get uiChecklistAllActive => 'Tout est actif !';

  @override
  String get uiChecklistHalfway => 'Plus de la moitié du chemin !';

  @override
  String get uiChecklistGreatStart => 'Bon début ! Continuez.';

  @override
  String get uiChecklistAlreadyDone => 'Déjà fait';

  @override
  String get uiSaveFolderIos =>
      'Enregistrement dans le dossier Documents de l\'app (géré par iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Enregistrement dans Downloads/Zap (géré par Android)';

  @override
  String get uiChooseDefaultReceiveFolder =>
      'Choisir le dossier de réception par défaut';

  @override
  String get uiSaveFolderWeb =>
      'Votre navigateur enregistre les téléchargements.';

  @override
  String get uiAnalyticsTitle => 'Aidez-nous à améliorer le produit';

  @override
  String get uiAnalyticsSubtitle =>
      'Partager des données anonymes de connexion et de performance';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Impossible d\'enregistrer la préférence de mise à jour. Réessayez.';

  @override
  String get uiDiscoveryOn =>
      'On peut maintenant vous trouver par votre nom d\'utilisateur';

  @override
  String get uiDiscoveryOff => 'Recherche par nom d\'utilisateur désactivée';

  @override
  String get uiVisibilityUpdated => 'Visibilité mise à jour';

  @override
  String get uiFriendRequestsOn => 'Demandes d\'ami activées';

  @override
  String get uiFriendRequestsOff => 'Demandes d\'ami désactivées';

  @override
  String get uiPresenceOnline => 'Vos amis vous voient en ligne';

  @override
  String get uiPresenceOffline => 'Vous apparaissez maintenant hors ligne';

  @override
  String get uiTurnOnNotifications => 'Activer les notifications';

  @override
  String get uiOpenSystemSettings => 'Ouvrir les réglages du système';

  @override
  String get uiNoDevicesFound => 'Aucun appareil trouvé';

  @override
  String get uiFriendRequestSent => 'Demande envoyée';

  @override
  String get uiFriendRequestReceived => 'Demande reçue';

  @override
  String get uiNoPendingRequests => 'Aucune demande en attente';

  @override
  String get uiNoPendingRequestsBody =>
      'Les nouvelles demandes apparaîtront ici.';

  @override
  String get uiAddFirstFriend => 'Ajoutez votre premier ami';

  @override
  String get uiAddFirstFriendBody =>
      'Partagez des fichiers par Internet avec des personnes de confiance.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Demande reçue • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Retirer l\'appareil enregistré ?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'Retirer « $p0 » de votre liste d\'appareils ? Il réapparaîtra si vous ouvrez Zap sur cet appareil.\n\nDernière activité : $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Appareil enregistré retiré';

  @override
  String get uiRemoveDeviceFailed =>
      'Impossible de retirer l\'appareil. Réessayez.';

  @override
  String uiSentToPeer(String p0) {
    return 'Envoyé à $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Reçu de $p0';
  }

  @override
  String get uiDismissPreview => 'Fermer l\'aperçu';

  @override
  String get uiCategoryMusicAudio => 'Musique et audio';

  @override
  String get uiCategoryDocuments => 'Documents';

  @override
  String get uiCategoryArchives => 'Archives';

  @override
  String get uiTransferWasCancelled => 'Le transfert a été annulé.';

  @override
  String get uiTransferFailedToComplete => 'Le transfert n\'a pas pu aboutir.';

  @override
  String get uiInvalidQrCode => 'Code QR non valide';

  @override
  String get uiFileSendFailed => 'Échec de l\'envoi du fichier';

  @override
  String get uiNoNotificationsYet => 'Aucune notification pour l\'instant';

  @override
  String get uiNoNotificationsBody =>
      'Les transferts et demandes d\'ami apparaîtront ici.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0 : activé';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0 : désactivé';
  }

  @override
  String get uiGreetingAnonymous => 'Salut';

  @override
  String uiGreetingNamed(String p0) {
    return 'Salut, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap n\'a pas pu accéder au trousseau sécurisé. Installez la dernière version Mac et autorisez l\'accès au trousseau macOS si on vous le demande.';

  @override
  String get uiDesktopUpdateTitle => 'Mises à jour de l\'app';

  @override
  String get uiDesktopUpdatePreference => 'Préférence de mise à jour';

  @override
  String get uiDesktopUpdateManual => 'Vérifications manuelles uniquement';

  @override
  String get uiDesktopUpdateNotify => 'Me prévenir au démarrage';

  @override
  String get uiDesktopUpdateAutomatic =>
      'Installer automatiquement au démarrage';

  @override
  String get uiDesktopUpdateCheck => 'Rechercher des mises à jour';

  @override
  String get uiDesktopUpdateInstall => 'Installer et redémarrer';

  @override
  String get uiDesktopUpdateCancel => 'Annuler la mise à jour en attente';

  @override
  String get uiDesktopUpdateDescription =>
      'La vérification se répète toutes les 6 heures tant que Zap est ouvert. Les mises à jour attendent la fin des transferts en cours.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap ne vérifie que lorsque vous choisissez Rechercher des mises à jour. L\'installation attend la fin des transferts en cours.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Les mises à jour ne sont pas disponibles dans cette version. Installez une version officielle.';

  @override
  String get uiDesktopUpdateAvailableTitle =>
      'Une mise à jour de Zap est disponible';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 est prêt. Ouvrez Réglages → Mises à jour de l\'app pour l\'installer.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Vérifiez quand vous le souhaitez.';

  @override
  String get uiDesktopUpdateChecking => 'Recherche de mises à jour…';

  @override
  String get uiDesktopUpdateCurrent => 'Vous avez la dernière version.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'La version $p0 est disponible.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Téléchargement de la mise à jour… $p0 %';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Mise à jour téléchargée. En attente de la fin des transferts avant de redémarrer.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Installation de la mise à jour. Zap va se rouvrir…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Déplacez Zap dans un dossier Applications accessible en écriture, puis réessayez.';

  @override
  String get uiDesktopUpdateFailed =>
      'La mise à jour n\'a pas pu aboutir. Vérifiez votre connexion et réessayez.';

  @override
  String get uiChecklistGetStarted => 'Configurons tout ça !';

  @override
  String get uiThemeMatchDevice => 'Comme l\'appareil';

  @override
  String get uiThemeMatchDeviceHint => 'Clair ou sombre, selon votre appareil';

  @override
  String get uiLanguageMatchDevice => 'Langue de l\'appareil';

  @override
  String get uiRiskyFilesWarning =>
      'Certains fichiers peuvent exécuter du code sur votre appareil (par exemple .apk ou .exe). N’acceptez-les que si vous faites confiance à l’expéditeur.';

  @override
  String uiTransferFromSender(String p0) {
    return 'De $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Toujours accepter de $p0';
  }

  @override
  String get uiSomeone => 'Quelqu’un';

  @override
  String get uiThisFriend => 'cet ami';

  @override
  String get uiDeclineFailed => 'Impossible de refuser la demande';

  @override
  String get uiShareUsageDataTitle => 'Partager les données d’utilisation ?';

  @override
  String get uiShareUsageDataBody =>
      'Les rapports de plantage anonymes et les statistiques d’utilisation nous aident à corriger les bugs. Vos fichiers n’en font jamais partie. Vous pouvez modifier ce choix à tout moment dans les Réglages.';

  @override
  String get uiNotNow => 'Pas maintenant';

  @override
  String get uiAllow => 'Autoriser';

  @override
  String get uiOpenWithDefaultApp => 'Ouvrir avec l’appli par défaut';

  @override
  String get uiSendWithAnotherApp => 'Envoyer avec une autre appli';

  @override
  String get uiSendRequest => 'Envoyer la demande';

  @override
  String get uiResendMessageCopied =>
      'Message copié. Collez-le pour l’envoyer à l’expéditeur.';

  @override
  String get uiCopyResendRequest => 'Copier la demande de renvoi';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, « $p1 » ne m’est pas arrivé en entier. Pouvez-vous le renvoyer ? Zap reprend là où il s’était arrêté.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '« $p0 » ne m’est pas arrivé en entier. Pouvez-vous le renvoyer ? Zap reprend là où il s’était arrêté.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Demandez à $p0 de le renvoyer.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'La connexion a été interrompue avant la fin de ce fichier.';

  @override
  String get uiStalled => 'Bloqué';

  @override
  String get uiCalculating => 'Calcul en cours…';

  @override
  String get uiBulkRemovedOne => '1 supprimé de l’historique';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 supprimés de l’historique';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 supprimés, $p1 en échec';
  }

  @override
  String get uiBulkSkippedOne =>
      '1 ignoré : le fichier n’est plus sur cet appareil';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 ignorés : les fichiers ne sont plus sur cet appareil';
  }

  @override
  String get uiSearchHistory => 'Rechercher dans l’historique';

  @override
  String get uiSharedStat => 'Partagé';

  @override
  String get uiFileKindImage => 'Image';

  @override
  String get uiFileKindVideo => 'Vidéo';

  @override
  String get uiFileKindDocument => 'Document';

  @override
  String get uiFileKindArchive => 'Archive';

  @override
  String get uiFileKindFile => 'Fichier';

  @override
  String get uiSelect => 'Sélectionner';

  @override
  String get uiReview => 'Examiner';

  @override
  String get uiWaitingForYourDecision => 'En attente de votre décision';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Connexion locale indisponible. Choisissez un appareil proche sur le même Wi-Fi ou utilisez Internet.';

  @override
  String get uiCouldNotSignOut => 'Impossible de se déconnecter. Réessayez.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Ce code ne contient qu’un identifiant. Demandez son @pseudo, puis recherchez-le ici.';

  @override
  String get uiAddFriendScanMismatch =>
      'Cette personne ne correspond pas au code scanné. Aucune demande n’a été envoyée.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'Ajouter $p0 ?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap lui enverra une demande d’ami. Vérifiez qu’il s’agit bien de la bonne personne.';

  @override
  String get uiFriendCodeScanHint =>
      'Ceci est un code d’ami. Utilisez « Trouver des personnes » pour ajouter des amis.';

  @override
  String get uiTorchOff => 'Éteindre la lampe torche';

  @override
  String get uiTorchOn => 'Allumer la lampe torche';

  @override
  String get uiShareConnectionLink => 'Partager le lien de connexion';

  @override
  String get uiQrConnectLabel => 'Code QR pour se connecter à cet appareil';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Plus de $p0 : envoyez par Wi-Fi ou à proximité, sinon l’envoi par Internet échouera.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Espace insuffisant dans $p0 : choisissez un autre dossier.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Impossible d’enregistrer dans $p0 : choisissez un autre dossier.';
  }

  @override
  String get uiYou => 'Vous';

  @override
  String get uiAdd => 'Ajouter';

  @override
  String get uiYourEmail => 'votre e-mail';

  @override
  String get uiAboutLegalese => '© 2026 Auteurs de Zap';

  @override
  String get uiDeleteConfirmPhrase => 'SUPPRIMER';

  @override
  String uiTypePhrase(String p0) {
    return 'Saisissez $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Cette action supprime définitivement votre compte, votre profil et les métadonnées de vos transferts. Saisissez $p0 pour débloquer l’action finale.';
  }
}
