// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Profil';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get friendsTitle => 'Freunde';

  @override
  String get receiveTitle => 'Empfangen';

  @override
  String get sendTitle => 'Senden';

  @override
  String get themeTitle => 'Design';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get trayOpenZap => 'Zap öffnen';

  @override
  String get trayStatusTransferring => 'Zap – Übertragung läuft';

  @override
  String get trayStatusReady => 'Zap – Empfangsbereit';

  @override
  String get trayCloseMessage =>
      'Zap läuft weiter im Infobereich. Beende es über das Menü im Infobereich.';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingFinish => 'Los geht’s';

  @override
  String get onboardingSetupChecklist => 'Einrichtungs-Checkliste starten';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Geräte entdecken';

  @override
  String get onboardingDiscoverDescription =>
      'Geräte in der Nähe erscheinen sofort. Kein Koppeln, keine Passwörter – einfach tippen und los.';

  @override
  String get onboardingSelectTitle => 'Dateien auswählen';

  @override
  String get onboardingSelectDescription =>
      'Fotos, Videos, Dokumente. Stapeln und alles auf einmal senden.';

  @override
  String get onboardingTransferTitle => 'Sofortige Übertragung';

  @override
  String get onboardingTransferDescription =>
      'Sieh zu, wie Dateien in Echtzeit durch den Raum wandern. Keine Cloud, kein Warten.';

  @override
  String get onboardingVerifyTitle => 'Immer verifiziert';

  @override
  String get onboardingVerifyDescription =>
      'Jede Übertragung wird Ende-zu-Ende verifiziert, damit Dateien genau so ankommen, wie sie gesendet wurden.';

  @override
  String get qrMyCodeTitle => 'Mein QR-Code';

  @override
  String get qrSetupNotReadyTitle => 'QR-Einrichtung ist noch nicht bereit';

  @override
  String get qrSetupNotReadyMessage =>
      'Warte, bis die Geräteregistrierung abgeschlossen ist, und öffne diesen Bildschirm dann erneut.';

  @override
  String get qrScanToConnect => 'Zum Verbinden scannen';

  @override
  String get qrConnectionCode => 'Verbindungscode';

  @override
  String get qrCopyConnectionCode => 'Code kopieren';

  @override
  String get qrConnectionCodeCopied => 'Verbindungscode kopiert';

  @override
  String get qrShowConnectionDetails => 'Verbindungsdetails anzeigen';

  @override
  String get qrHideConnectionDetails => 'Verbindungsdetails ausblenden';

  @override
  String get qrConnectionDetailsWarning =>
      'Teile diesen Code nur mit Personen, mit denen du dich verbinden möchtest.';

  @override
  String get ui4d2cf951 => 'Verbinden…';

  @override
  String ui65393754(String p0) {
    return 'Empfangen… $p0 %';
  }

  @override
  String get ui76fc465e => 'Etwas ist schiefgelaufen';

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
      'Elektrisches Blau mit warmen Bernstein-Akzenten bei Übertragungen.';

  @override
  String get uif39caff4 => 'Lila Social-Glow mit blauen Verbindungsakzenten.';

  @override
  String get ui3c45c2e2 =>
      'Bernsteinfarbene Bewegung mit lebendigen grünen Abschlussakzenten.';

  @override
  String get ui29cc3b47 => 'Tageslicht';

  @override
  String get ui3f412a9e => 'Finsternis';

  @override
  String get uifc321421 => 'Mitternacht';

  @override
  String get uic2954bc2 => 'Zurück';

  @override
  String get uicd86acc3 => 'Schließen';

  @override
  String get ui9c70263c => 'Farbmuster';

  @override
  String get ui35afca3b => 'Abbrechen';

  @override
  String get uif28e14cf => 'Senden';

  @override
  String get uiabcd3a39 => 'Datei entfernen';

  @override
  String get uia0fee571 => 'Dateityp';

  @override
  String get ui1a36a166 => 'Fortschritt';

  @override
  String get ui826bac69 => 'Code kopieren';

  @override
  String get ui5a13e946 => 'Suche löschen';

  @override
  String get ui500e3555 => 'Passwort anzeigen';

  @override
  String get uicd577cde => 'Passwort ausblenden';

  @override
  String get uid36a45c0 =>
      'Teilen ist noch nicht bereit. Bitte versuche es erneut.';

  @override
  String get ui71ab25f5 =>
      'Einige ausgewählte Elemente konnten nicht gelesen werden.';

  @override
  String get ui521fb838 => 'Ausgewählte Dateien ersetzen?';

  @override
  String get uif18a56fc =>
      'Dein aktueller Entwurf wird durch die Dateien aus dem Explorer ersetzt.';

  @override
  String get uie4d54f63 => 'Ersetzen';

  @override
  String get uic7d473a => 'Zap beenden?';

  @override
  String get uiac87c7d =>
      'Aktive Übertragungen werden unterbrochen. Du kannst sie wiederholen, wenn Zap wieder geöffnet ist.';

  @override
  String get uic7b3d356 => 'Beenden';

  @override
  String get ui545ead3e => 'Zwischenablage ist leer';

  @override
  String get uicdff6b87 => 'Zwischenablage konnte nicht gelesen werden';

  @override
  String get uifbaf1b33 => 'Ziel-Synchronisierung';

  @override
  String get ui2bb86d40 => 'Geräte und gespeicherte Ziele werden geladen';

  @override
  String get ui4e570d50 => 'Freunde-Synchronisierung';

  @override
  String get ui327af582 => 'Freunde und geteilte Ziele werden geladen';

  @override
  String get uiba669c74 => 'Übertragung läuft im Hintergrund';

  @override
  String get uic60cabbb =>
      'iOS erlaubt etwa 30 Sekunden – lass die App bei großen Dateien geöffnet.';

  @override
  String get uid3c61db7 => 'Benachrichtigungszentrale';

  @override
  String get ui6d267c97 => 'Alle als gelesen markieren';

  @override
  String get ui797a9445 => 'Alle löschen';

  @override
  String get ui265915f3 => 'Schließen';

  @override
  String get uib057c8ee => 'An Gerät senden';

  @override
  String get ui766a583e => 'Übertragung starten';

  @override
  String get uif629ec3e => 'Einrichtungs-Checkliste';

  @override
  String get ui27ad7c16 => 'Aus Zwischenablage einfügen';

  @override
  String get ui381d190f => 'Benachrichtigungen';

  @override
  String get ui9cb97ca5 => 'Unsichtbar werden';

  @override
  String get ui48363871 =>
      'Freunde sehen dich als offline, bis du das wieder einschaltest. Übertragungen, die du selbst startest, funktionieren weiter.';

  @override
  String get ui24d8dcdf => 'Status konnte nicht aktualisiert werden';

  @override
  String get ui48ef35cc => 'Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get uie9ec213f => 'Schnellaktionen';

  @override
  String get ui8f185e21 => 'Text oder Link senden';

  @override
  String get ui6bbd49b1 => 'Notizen und Links teilen';

  @override
  String get ui34f48578 => 'Dateien senden';

  @override
  String get uieae74749 => 'Beliebige Dateien oder Medien teilen';

  @override
  String get ui13badd69 => 'Dateien empfangen';

  @override
  String get ui94f2d1a3 => 'QR-Code zum Verbinden anzeigen';

  @override
  String get ui334aaf1b => 'QR scannen';

  @override
  String get uiadef371b => 'QR-Code eines Geräts scannen';

  @override
  String get ui4b058728 => 'Einstellungen';

  @override
  String get ui4c7552b0 => 'Einstellungen verwalten';

  @override
  String get ui50e888fe => 'Zuletzt';

  @override
  String get ui708cee6e => 'Keine aktuellen Aktivitäten';

  @override
  String get ui9e549ac6 =>
      'Deine abgeschlossenen Übertragungen erscheinen hier.';

  @override
  String get ui5213420e => 'Prüfe deinen Posteingang';

  @override
  String get ui679a51e9 => 'Passwort zurücksetzen';

  @override
  String uidcd01328(String p0) {
    return 'Wir haben einen Link zum Zurücksetzen an $p0 gesendet';
  }

  @override
  String get ui1742ce50 =>
      'Gib deine E-Mail-Adresse ein und wir senden dir einen Link zum Zurücksetzen.';

  @override
  String get ui5b7ba2af => 'Zurück zur Anmeldung';

  @override
  String get ui43352167 => 'E-Mail';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Bitte gib deine E-Mail-Adresse ein';

  @override
  String get uib3bf70c => 'Bitte gib eine gültige E-Mail-Adresse ein';

  @override
  String get uie10f2988 => 'Link zum Zurücksetzen senden';

  @override
  String get ui16437fb6 => 'Benutzername gespeichert';

  @override
  String get uif074a3a2 => 'Benutzername nicht mehr verfügbar';

  @override
  String get ui1086715 =>
      'Wähle einen anderen Benutzernamen und versuche es erneut.';

  @override
  String get uife04fc0 => 'Benutzername konnte nicht gespeichert werden';

  @override
  String get uiddea5a0d => 'Wähle deinen Benutzernamen';

  @override
  String get uif86cc04a =>
      'Mit einem eindeutigen Benutzernamen finden dich Freunde in Zap.';

  @override
  String get uiab43d664 => 'Weiter';

  @override
  String get ui1ed888f4 => 'Jetzt anmelden';

  @override
  String get ui377594b4 => 'Starte mit einem registrierten Konto';

  @override
  String get ui2cc30838 => 'Passwort';

  @override
  String get uif8b9b41 => 'Bitte gib dein Passwort ein';

  @override
  String get uic936ae54 => 'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get ui844e6efc => 'Angemeldet bleiben';

  @override
  String get uie2619568 => 'Passwort vergessen?';

  @override
  String get ui744be623 => 'Anmelden';

  @override
  String get ui50dc6622 => 'Konto erstellen';

  @override
  String get ui54251ef9 => 'Erstelle ein Konto, um fortzufahren';

  @override
  String get ui3ec793ba => 'Bestätigungs-E-Mail gesendet.';

  @override
  String get uid92a8284 => 'E-Mail bestätigt. Zap wird geöffnet.';

  @override
  String get ui39cc21f6 => 'Warte weiterhin auf Bestätigung.';

  @override
  String get ui50ec3767 => 'Bestätige deine E-Mail-Adresse';

  @override
  String get ui8904008f =>
      'Öffne den Link, den wir dir gesendet haben, und kehre dann hierher zurück.';

  @override
  String get uifdf49204 => 'Bestätigungsstatus prüfen';

  @override
  String ui45102e8a(String p0) {
    return 'E-Mail erneut senden ($p0 s)';
  }

  @override
  String get ui329d64e6 => 'E-Mail erneut senden';

  @override
  String get ui7f914f2a => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get uif481a681 => 'E-Mail oder Passwort ist falsch.';

  @override
  String get ui8e631098 => 'Prüfe E-Mail und Passwort und versuche es erneut.';

  @override
  String get uid3bc332e => 'Dieses Konto wurde deaktiviert.';

  @override
  String get ui956341cc =>
      'Das Konto konnte nicht erstellt werden. Versuche dich anzumelden oder nutze eine andere E-Mail-Adresse.';

  @override
  String get uic9e0e45c => 'Wähle ein stärkeres Passwort.';

  @override
  String get ui3d1de66e =>
      'Zu viele Versuche. Bitte warte einen Moment und versuche es erneut.';

  @override
  String get ui12b2ce2a =>
      'Die Anmeldung mit E-Mail und Passwort ist nicht aktiviert.';

  @override
  String get uidac1b838 =>
      'Diese Anmeldemethode ist bereits mit einem anderen Konto verknüpft.';

  @override
  String get uia7731081 => 'Bitte melde dich erneut an, um fortzufahren.';

  @override
  String get ui637088ba =>
      'Dieser Link ist abgelaufen. Fordere einen neuen an.';

  @override
  String get uia20799ab =>
      'Dieser Link ist nicht mehr gültig. Fordere einen neuen an.';

  @override
  String get ui1553cfbc =>
      'Der Benutzername ist bereits vergeben. Bitte wähle einen anderen.';

  @override
  String get ui3cf999d2 => 'Benutzername erfüllt die Anforderungen nicht.';

  @override
  String get uib583a9e3 => 'Ungültiges Format des Benutzernamens.';

  @override
  String get uib3c04cad => 'Du hast keine Berechtigung für diese Aktion.';

  @override
  String get uiad7b0fa9 => 'Bitte melde dich an, um fortzufahren.';

  @override
  String get ui452214db =>
      'Dienst vorübergehend nicht verfügbar. Versuche es später erneut.';

  @override
  String get ui24546606 => 'Update installiert';

  @override
  String ui98f5003c(String p0) {
    return 'Patch $p0 wurde heruntergeladen. Starte Zap neu, um das Update abzuschließen.';
  }

  @override
  String get uic309c973 =>
      'Ein neues Update wurde heruntergeladen. Starte Zap neu, um es anzuwenden.';

  @override
  String get ui8dfd6c42 => 'Zap wird gestartet…';

  @override
  String get uibbcf88 => 'Zap wird geöffnet…';

  @override
  String get uid36ed6cc => '3–20 Buchstaben, Zahlen oder Unterstriche';

  @override
  String get ui1c08d4d9 => 'Benutzername';

  @override
  String get uic6127a81 => 'dein_name';

  @override
  String get ui373bfc47 => 'Verwende 3–20 Buchstaben, Zahlen oder Unterstriche';

  @override
  String get uiacf22070 => 'Wähle einen verfügbaren Benutzernamen';

  @override
  String get ui56a785a9 => 'Über Benutzernamen auffindbar sein';

  @override
  String get uid450faf4 =>
      'Diese Einstellung ist unabhängig von der E-Mail-Suche und kann später geändert werden.';

  @override
  String get uif88ce2e9 => 'Passwortstärke';

  @override
  String get ui49614039 => 'Ich stimme den Nutzungsbedingungen zu';

  @override
  String get ui2e6acad => 'Bedingungen erforderlich';

  @override
  String get ui909885ac => 'Bitte akzeptiere die Nutzungsbedingungen.';

  @override
  String get uid0c9f614 =>
      'Bestätigungs-E-Mail gesendet. Prüfe deinen Posteingang.';

  @override
  String get ui9010932f => 'Vollständiger Name';

  @override
  String get ui45e079f8 => 'Max Mustermann';

  @override
  String get ui55f3e10b => 'Bitte gib deinen Namen ein';

  @override
  String get ui5ad9dc20 => 'Passwort bestätigen';

  @override
  String get uia8bf4976 => 'Passwörter stimmen nicht überein';

  @override
  String get ui2c681f6f => 'Suche ist gerade nicht möglich';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 Anfragen angenommen';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 Anfragen angenommen';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 Anfragen abgelehnt';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 Anfragen abgelehnt';
  }

  @override
  String get ui1b6055cb => 'Freund entfernen';

  @override
  String uie3423280(String p0) {
    return 'Möchtest du $p0 wirklich entfernen?';
  }

  @override
  String get ui21a5901d => 'Entfernen';

  @override
  String get ui690f1139 => 'Nutzer blockieren';

  @override
  String ui36189d23(String p0) {
    return '$p0 blockieren? Diese Person kann dich dann nicht mehr finden oder neue Anfragen senden.';
  }

  @override
  String get uibd074002 => 'Blockieren';

  @override
  String get uib0a2dbb9 => 'Nutzer konnte nicht blockiert werden';

  @override
  String get ui1e440972 =>
      'Suche zuerst nach jemandem, den du hinzufügen kannst';

  @override
  String get ui765bc5a9 => 'E-Mail-Suche';

  @override
  String get ui3c2dfe59 => 'Verborgen';

  @override
  String get ui9dada1a2 =>
      'Andere können dich über den Anfang deiner E-Mail-Adresse finden.';

  @override
  String get ui8acc49b4 =>
      'Dein Profil erscheint nicht in der E-Mail-Suche unter „Personen finden“.';

  @override
  String get uif955511d => 'Personen finden';

  @override
  String get ui6e1e19e9 => 'Nach Nutzername oder E-Mail suchen';

  @override
  String get ui63cc7b7a => 'Freunde';

  @override
  String get ui65720d51 => 'Verwalte deine Kontakte und Anfragen';

  @override
  String get ui47a22ca6 => 'Freundschaftsanfrage gesendet';

  @override
  String get ui499ffd12 => 'Neue Freundschaftsanfrage';

  @override
  String uie3932ed8(String p0) {
    return '$p0 hat dir eine Freundschaftsanfrage gesendet.';
  }

  @override
  String get ui8e251a0d => 'Freund entfernt';

  @override
  String get ui83750471 => 'Freund konnte nicht entfernt werden';

  @override
  String get uia12c6979 => 'Favorit konnte nicht aktualisiert werden';

  @override
  String get uid4027991 => 'Freundschaftsanfrage angenommen';

  @override
  String get uid349b94e => 'Anfrage konnte nicht angenommen werden';

  @override
  String get ui3bde9a3a => 'Freundschaftsanfrage abgelehnt';

  @override
  String get ui584d551d => 'Anfrage konnte nicht abgelehnt werden';

  @override
  String get ui84cf15cb => 'Freundschaftsanfrage zurückgezogen';

  @override
  String get ui266258b4 => 'Anfrage konnte nicht zurückgezogen werden';

  @override
  String get uif4392052 => 'Nutzer blockiert';

  @override
  String get ui33be84c3 => 'Blockierung aufgehoben';

  @override
  String get ui71322d9f => 'Freund-Details';

  @override
  String get ui13788018 => 'Dateien schnell teilen';

  @override
  String get ui95ed8147 => 'Aus Favoriten entfernen';

  @override
  String get ui90dc84ec => 'Als Favorit markieren';

  @override
  String get ui67624834 => 'Freunde suchen';

  @override
  String get ui5cf817d2 => 'Erhalten';

  @override
  String get ui3171a39a => 'Sammelaktionen';

  @override
  String get ui74b18739 => 'Alle Anfragen annehmen?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'Damit werden $p0 eingehende Anfragen angenommen.';
  }

  @override
  String get ui77e04f49 => 'Alle Anfragen ablehnen?';

  @override
  String uib763d4a9(String p0) {
    return 'Damit werden $p0 eingehende Anfragen abgelehnt.';
  }

  @override
  String get uie28dfb9f => 'Gesendet';

  @override
  String get uia183c9ef => 'Bestätigen';

  @override
  String get ui3074e04b => 'Weitere Aktionen';

  @override
  String get uif42ffecf => 'Offline oder unsichtbar';

  @override
  String get ui50b26149 => 'Annehmen';

  @override
  String get ui58eaef39 => 'Ablehnen';

  @override
  String get uif47caeb8 => 'Geräte in der Nähe sofort finden';

  @override
  String get ui4b7508ea =>
      'Geräte in deinem lokalen WLAN oder Hotspot erscheinen sofort. Keine Kopplungscodes, kein Aufwand.';

  @override
  String get uiecaa0a37 => 'Kein Koppeln nötig';

  @override
  String get ui3b47703b => 'Lokales WLAN & Hotspot';

  @override
  String get ui91174e97 => 'Android & Windows';

  @override
  String get ui8da5a8b1 => 'Alles senden, unkomprimiert';

  @override
  String get uibe5273e7 =>
      'RAW-Fotos, 4K-Videos, ganze Ordner und große Archive. Alles kommt bitgenau identisch an.';

  @override
  String get ui23b67f3b => 'Original-4K & RAW';

  @override
  String get ui8cd313dd => 'Keine Größenbeschränkung';

  @override
  String get ui2d382b77 => 'Ganze Verzeichnisse';

  @override
  String get uic6706d3a => 'Höchstes Tempo, kein Umweg über die Cloud';

  @override
  String get ui8dca926a =>
      'Dateien fließen mit voller lokaler Bandbreite direkt von Gerät zu Gerät. Nichts berührt einen Cloud-Server.';

  @override
  String get uiad890318 => 'Bis zu 100+ MB/s';

  @override
  String get ui9cc40c3b => 'Null Cloud-Speicher';

  @override
  String get uibc3af3b2 => 'Funktioniert offline';

  @override
  String get uidf37cdd1 => 'Privat von Grund auf';

  @override
  String get ui4b56bf67 =>
      'Direkte Peer-to-Peer-Verbindung mit kryptografischer Verifizierung. Deine Übertragungen verlassen nie den Raum.';

  @override
  String get uia7f835fc => 'Ende-zu-Ende verifiziert';

  @override
  String get ui15661eb9 => '100 % auf dem Gerät';

  @override
  String get ui4265a5f2 => 'Direkte P2P-Verbindung';

  @override
  String get uie83ca5ee => 'Los geht’s';

  @override
  String get ui65f50b6b => 'Einrichtungs-Checkliste starten';

  @override
  String get ui49e4f6f5 => 'Volle Qualität';

  @override
  String get ui9570ab7e => 'Direktes P2P';

  @override
  String get uid8afe88c => 'Protokolle teilen ist im Web nicht verfügbar';

  @override
  String get ui6241dfc => 'Protokolldienst nicht verfügbar';

  @override
  String get uic595853 => 'Noch keine Protokolldatei vorhanden';

  @override
  String get uid7ecab2a => 'Protokolldatei ist leer';

  @override
  String get ui47971dfd => 'Protokolle löschen ist im Web nicht verfügbar';

  @override
  String get uid012157a => 'Protokolle gelöscht';

  @override
  String get ui5bce1716 => 'Export erstellt';

  @override
  String get ui2ffbfcdc => 'Export konnte nicht erstellt werden';

  @override
  String get ui9c9a92a1 => 'Konto gelöscht';

  @override
  String get ui644e46a1 => 'Konto konnte nicht gelöscht werden';

  @override
  String get ui76a85421 => 'Konto löschen';

  @override
  String get ui5a7b4d74 => 'Bestätigung';

  @override
  String get uicfeba444 => 'DELETE eingeben';

  @override
  String get ui7b5830fd => 'Gib dein Passwort ein';

  @override
  String get uid8100383 => 'Endgültig löschen';

  @override
  String get ui40192f12 => 'Konto & Daten';

  @override
  String get ui68ed19b4 => 'Gefahrenzone';

  @override
  String get ui4cbbbdfc => 'Export anfordern';

  @override
  String get uie87485d0 => 'Export bereit';

  @override
  String get ui6964bb19 => 'Herunterladen';

  @override
  String get ui37cb16ff => 'Datenschutzerklärung';

  @override
  String get ui70ad7706 => 'Nach Updates suchen';

  @override
  String get uif6458364 => 'E-Mail kopieren';

  @override
  String get ui88c6d8b5 => 'Abmelden';

  @override
  String get ui114b5092 => 'Auf diesem Gerät von Zap abmelden?';

  @override
  String get uicd17328e => 'Profil';

  @override
  String get ui81f51acc => 'App';

  @override
  String get ui58fd874f => 'Übertragungen';

  @override
  String get ui9ea4ff9 => 'Verbindung';

  @override
  String get ui31018b9f => 'Darstellung';

  @override
  String get uida76db83 => 'Datenschutz & Auffindbarkeit';

  @override
  String get uifb84c56c => 'Konto & Sicherheit';

  @override
  String get ui837a3d6 => 'Einrichtung';

  @override
  String get ui18916907 => 'Support & Info';

  @override
  String get uia0c93121 => 'Zugriff auf Fotos & Dateien';

  @override
  String get ui6a53f14d =>
      'Wähle Dateien zum Senden und einen Ordner für empfangene Dateien.';

  @override
  String get ui1684f7fd => 'QR-Kopplung per Kamera';

  @override
  String get uibb8748ee =>
      'Zum Koppeln von Geräten durch Scannen von QR-Codes.';

  @override
  String get uied8c0511 => 'Hintergrund-Benachrichtigungen';

  @override
  String get ui8693f92b =>
      'Um dich zu benachrichtigen, wenn Übertragungen im Hintergrund fertig sind.';

  @override
  String get ui363398db => 'Noch kein Export erstellt';

  @override
  String get uiff45ebb4 => 'Support-E-Mail kopiert';

  @override
  String get uie90c6bba => 'Sende deine erste Datei';

  @override
  String get ui829f4dad => 'Füge einen Freund hinzu';

  @override
  String get ui3c004cbe => 'Übertragungs-Benachrichtigungen einrichten';

  @override
  String get ui9978a05f => 'Scanne einen QR-Code';

  @override
  String get ui547179c9 => 'QR-Empfänger verbinden';

  @override
  String get ui9eacf9c8 => 'Profil & Avatar anpassen';

  @override
  String get uibc3b88aa => 'Online';

  @override
  String get ui31c91431 => 'Meinen QR zeigen';

  @override
  String get ui27acf320 => 'Geräte';

  @override
  String get ui6c31e08c => 'Profil bearbeiten';

  @override
  String uid479447a(String p0) {
    return 'Link zum Zurücksetzen des Passworts an $p0 senden?';
  }

  @override
  String get ui54c6f521 => 'Link senden';

  @override
  String get ui38e640cf => 'E-Mail zum Zurücksetzen gesendet';

  @override
  String get ui336da2ba =>
      'E-Mail zum Zurücksetzen konnte nicht gesendet werden';

  @override
  String get ui54d2ca80 => 'Kontodaten & Export';

  @override
  String get uia4b2c4d7 =>
      'Übertragungsverlauf exportieren oder Kontodaten verwalten';

  @override
  String ui6d09e012(String p0) {
    return 'Link zum Zurücksetzen des Passworts an $p0 senden';
  }

  @override
  String get ui8a2b0259 => 'Sprache auswählen';

  @override
  String get uif93c7238 => 'Design auswählen';

  @override
  String get ui4eaf7c92 => 'Design';

  @override
  String get ui9a73db9b => 'Sprache';

  @override
  String uid238c97c(String p0) {
    return 'Aktuell: $p0';
  }

  @override
  String get uid1d5de63 => 'Verbindungsrouting';

  @override
  String get ui70ef668d => 'Routing-Einstellungen aktualisiert';

  @override
  String get uifc85b24a => 'Automatisch (empfohlen)';

  @override
  String get uicfe7e163 => 'Wählt automatisch die schnellste verfügbare Route.';

  @override
  String get ui22fab1fb => 'Lokales Netzwerk (LAN) erzwingen';

  @override
  String get ui1569be44 =>
      'Nur direkte Verbindungen. Internet-Relays sind deaktiviert.';

  @override
  String get ui98651be4 => 'Privacy-Relay (nur TURN)';

  @override
  String get ui71aeb879 =>
      'Leitet den gesamten Verkehr über Relay-Server. Verbirgt deine IP.';

  @override
  String get uieaa9a274 => 'Eigene STUN/TURN-Server';

  @override
  String get ui71c0f1f0 =>
      'stun:my-server.com:3478\n(einer pro Zeile, optional)';

  @override
  String get ui61efb279 => 'Änderungen speichern';

  @override
  String get ui7d7f936a => 'Automatisch (beste Route)';

  @override
  String get uib66ebd5a => 'Erweiterte Verbindungseinstellungen';

  @override
  String get ui2bf6e11a =>
      'Desktop-Einstellungen konnten nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get uidb418603 => 'Desktop-Verhalten';

  @override
  String get ui3a50cdbd => 'Beim Schließen von Zap';

  @override
  String get uibf2098b8 => 'Mit Windows starten';

  @override
  String get uic9d7cf4d => 'Zap zum Explorer-Menü „Senden an“ hinzufügen';

  @override
  String get uia61983c1 => 'Abgeschlossene Übertragungen';

  @override
  String get uie72ef35f => 'Bei fertigen Dateien benachrichtigen';

  @override
  String get uic07e2bc4 => 'Übertragungsanfragen';

  @override
  String get ui23d195e1 => 'Bei eingehenden Dateien benachrichtigen';

  @override
  String get uid40ba662 => 'Soundeffekte';

  @override
  String get ui9398a773 =>
      'Ton abspielen, wenn Übertragungen fertig sind oder fehlschlagen';

  @override
  String get uiaf2641f5 => 'Haptisches Feedback';

  @override
  String get uic21b5ad6 => 'Vibration bei Tippen und Ergebnissen';

  @override
  String get uiecb1db73 => 'Ruhezeiten & Ausnahmen';

  @override
  String get ui442ba761 =>
      'Ruhezeiten planen und Benachrichtigungen pro Freund festlegen';

  @override
  String get uib9d1cbf9 =>
      'Benutzernamen-Suche, E-Mail-Sichtbarkeit, Einladungen & blockierte Nutzer';

  @override
  String get uia2e83a6c => 'Berechtigungen und Optionen festlegen';

  @override
  String get uid3dc12ac => 'Support kontaktieren';

  @override
  String get ui541948d9 => 'Lies unsere Datenschutzversprechen';

  @override
  String get ui51325705 => 'Problem melden';

  @override
  String get uie8f636f6 => 'Protokolle oder Feedback per E-Mail senden';

  @override
  String get uid98ffb79 => 'Über Zap';

  @override
  String get uie0635379 => 'Version und rechtliche Hinweise';

  @override
  String get ui9ccbf986 => 'Standard-Speicherort';

  @override
  String get uic4e2f181 => 'Wird geladen…';

  @override
  String get ui254f60a5 => 'Auswahl…';

  @override
  String get uia1de2fdd => 'Ändern';

  @override
  String get uie1eb1c2f => 'Umgang mit Duplikaten';

  @override
  String get uib10902e => 'Aktion bei vorhandenen Dateien';

  @override
  String get ui509b7286 => 'Von Freunden automatisch annehmen';

  @override
  String get uieeb2e737 => 'Dialog für vertraute Freunde überspringen';

  @override
  String get ui87c520ea => 'Daten & Speicher';

  @override
  String get ui2f9e56fd => 'Übertragungen gesamt';

  @override
  String get ui8ff341c9 => 'Gesendete Daten';

  @override
  String get ui1ebf690 => 'Empfangene Daten';

  @override
  String get uife7aeb98 => 'Übertragene Daten gesamt';

  @override
  String get uie54b24e9 => 'Übertragungsverlauf löschen';

  @override
  String get ui10a76e23 => 'Verlauf löschen?';

  @override
  String get ui6cd71667 =>
      'Damit werden alle Einträge im Übertragungsverlauf endgültig gelöscht.';

  @override
  String get ui4a57fc2 => 'Löschen';

  @override
  String get uif77ba266 => 'Übertragungsverlauf gelöscht';

  @override
  String get uic737aba3 => 'Name darf nicht leer sein';

  @override
  String get ui2247edc5 => 'Profil aktualisiert';

  @override
  String get uia2efbfb7 => 'Profil konnte nicht aktualisiert werden';

  @override
  String get ui4e167b8c => 'Anzeigename';

  @override
  String get uida35da87 => 'Gib deinen Namen ein';

  @override
  String get ui319d40af => 'Benutzername konnte nicht geändert werden';

  @override
  String get ui7dbb062c =>
      'Er ist möglicherweise schon vergeben. Wähle einen anderen und versuche es erneut.';

  @override
  String get ui9560812f => 'Benutzernamen ändern';

  @override
  String get ui4d2d5d68 => 'Speichern';

  @override
  String get uibe88f667 =>
      'Systemberechtigung und In-App-Benachrichtigungseinstellungen';

  @override
  String get ui66fb0320 => 'In-App-Benachrichtigungseinstellungen';

  @override
  String get uic663e65c =>
      'Diese Schalter werden auf diesem Gerät gespeichert und ändern nur, was Zap anzeigt.';

  @override
  String get uie1ff4a96 => 'Eingehende Übertragungsanfragen';

  @override
  String get ui87ace084 =>
      'Zeigt eine Benachrichtigung, wenn dir jemand eine Datei senden möchte.';

  @override
  String get ui84605b6d => 'Übertragungsfortschritt';

  @override
  String get ui5d8a3798 => 'Zeigt Updates, während eine Übertragung läuft.';

  @override
  String get ui970e09a8 => 'Übertragungsabschluss';

  @override
  String get uibd5cf30d =>
      'Zeigt eine abschließende Benachrichtigung, wenn die Übertragung fertig ist.';

  @override
  String get ui721abce4 => 'Ruhezeiten';

  @override
  String get ui9eedccd0 =>
      'Unterdrückt alle Benachrichtigungen in diesem lokalen Zeitfenster.';

  @override
  String get uia5605bc0 => 'Beginn (HH:mm)';

  @override
  String get uid596144d => 'Ende (HH:mm)';

  @override
  String get uic08934ed => 'Ruhezeiten löschen';

  @override
  String get uia61b1804 => 'Zeitfenster speichern';

  @override
  String get ui79d57a06 => 'Erweiterte Ausnahmen';

  @override
  String get uiea0dd92d => 'Ausnahmen pro Freund oder pro Gerät aktivieren.';

  @override
  String get ui2eed3132 => 'Ausnahmen pro Freund';

  @override
  String get ui99605347 => 'Benachrichtigungsregeln pro Kontakt erlauben.';

  @override
  String get ui25d3a27d => 'Freundesregeln verwalten';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 eingerichtet';
  }

  @override
  String get ui5c7cd9d8 => 'Ausnahmen pro Gerät';

  @override
  String get ui3e9afb6a => 'Benachrichtigungsregeln pro Zielgerät erlauben.';

  @override
  String get ui97aa1d3 => 'Geräteregeln verwalten';

  @override
  String get ui760aaee6 => 'Benachrichtigungen aktiviert';

  @override
  String get ui43bcacf1 =>
      'Benachrichtigungen sind weiterhin aus. Du kannst sie später in den Systemeinstellungen aktivieren.';

  @override
  String get uif66eef1d =>
      'Benachrichtigungseinstellungen konnten nicht gespeichert werden';

  @override
  String get uid5487daf => 'Benachrichtigungsregeln für Freunde';

  @override
  String get uif998f5a9 => 'Benachrichtigungsregeln für Geräte';

  @override
  String get ui340586f3 => 'Anfragen';

  @override
  String get uieb58d4c7 => 'Abschluss';

  @override
  String get uifff00206 =>
      'Steuere Auffindbarkeit per Benutzername und E-Mail, Anfragen und Blockierungen';

  @override
  String get uiedfc4af6 => 'Kein Benutzername festgelegt';

  @override
  String get uia9ac1cbb => 'Über Benutzernamen finden';

  @override
  String get uia70e3092 =>
      'Andere können dein Konto über den Anfang deines Benutzernamens finden. Die Sichtbarkeit in der E-Mail-Suche ändert sich dadurch nicht.';

  @override
  String get ui1ac70285 => 'Neue Freundschaftsanfragen annehmen';

  @override
  String get ui432b5f5c =>
      'Schalte das aus, um keine neuen Anfragen über „Personen finden“ und QR zu erhalten.';

  @override
  String get ui21e3bb05 => 'Meinen Online-Status anzeigen';

  @override
  String get ui9e3aa962 =>
      'Schalte das aus, um für Freunde offline zu erscheinen, während du Zap nutzt.';

  @override
  String get ui987c7d5f => 'Blockierung aufheben';

  @override
  String get ui1ed50feb => 'Alle Dateien';

  @override
  String get ui277ef7e2 => 'Ausgewählte Dateien verwerfen?';

  @override
  String get uifbcf46f0 =>
      'Du hast einen Übertragungsstapel vorbereitet. Wenn du jetzt gehst, werden die ausgewählten Dateien entfernt.';

  @override
  String get ui1e706c21 => 'Verwerfen';

  @override
  String get uid233d38c => 'Weiter bearbeiten';

  @override
  String get ui4dce18e => 'Dateien auswählen';

  @override
  String get ui17ec53cb => 'Bilder';

  @override
  String get ui63609fed => 'Videos';

  @override
  String get ui88971439 => 'Audio';

  @override
  String get ui8fcacbf2 => 'Dokumente';

  @override
  String get ui542fed8a => 'Ordner';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 ausgewählt – gesamt $p1';
  }

  @override
  String get uib27e438d => 'Wähle zuerst Dateien und dann ein Ziel.';

  @override
  String get uie71d1b30 => 'Dateien';

  @override
  String get uia6478e7c => 'Größe';

  @override
  String get ui7914d749 => 'Geschätzt';

  @override
  String get ui48d3f4c1 =>
      'Schneller im selben WLAN, langsamer über das Internet.';

  @override
  String get uif99fb30d => 'Ungültige Dateien entfernen';

  @override
  String get ui7c773c02 => 'Keine Dateien ausgewählt';

  @override
  String get uib1bca6e =>
      'Füge Dateien oder einen Ordner hinzu, um einen Übertragungsstapel zu erstellen.';

  @override
  String get uife07306 => 'Name';

  @override
  String get uid155d06d => 'Typ';

  @override
  String get uieb66e456 => 'Pfad';

  @override
  String get ui8dd31791 => 'Fertig';

  @override
  String get uib7b36609 => 'Ziel wählen';

  @override
  String get uidd45c7bb => 'Dateien hinzufügen';

  @override
  String get uiee6f9829 => 'Stattdessen QR-Code scannen';

  @override
  String get uiee58d1e6 => 'Ungültige Datei';

  @override
  String get uic554a193 => 'Dateigröße ist ungültig.';

  @override
  String get uif1892a1a => 'Datei zu groß';

  @override
  String ui3ee793bb(String p0) {
    return 'Maximale Größe ist $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'Von diesem Gerät kann nicht gesendet werden';

  @override
  String get ui15fdc3ba =>
      'Dieses Gerät kann keine direkten Verbindungen herstellen. Aktualisiere Zap oder sende von einem anderen Gerät.';

  @override
  String get uia7785792 => 'Freund erforderlich';

  @override
  String get uif572bb6b => 'Du kannst Dateien nur an Freunde senden.';

  @override
  String get ui1ad8fd82 => 'Stapel zu groß';

  @override
  String uif1a39bc(String p0) {
    return 'Gesamtgröße überschreitet $p0 GB.';
  }

  @override
  String get uiad344b0c => 'Freund scheint offline zu sein';

  @override
  String ui6683a89c(String p0) {
    return '$p0 scheint offline zu sein. Anfrage trotzdem senden?';
  }

  @override
  String get ui95b82514 => 'Trotzdem senden';

  @override
  String get ui81d492e6 => 'Limit erreicht';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Du kannst bis zu $p0 Anfrage(n) pro $p1 an denselben Empfänger senden. Versuche es in $p2 erneut.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 Übertragung(en) in der Warteschlange';
  }

  @override
  String get ui6fb649ee =>
      'Übertragung konnte nicht gestartet werden. Bitte wiederholen.';

  @override
  String get uie3cc5c0a => 'Aus der Warteschlange entfernt';

  @override
  String get uifc966021 => 'Gerät nicht bereit';

  @override
  String get uiae9f3da4 => 'Bitte versuche es gleich noch einmal.';

  @override
  String get ui9021f278 => 'Warte auf Verbindung des Absenders…';

  @override
  String get ui92243173 => 'Übertragung angenommen';

  @override
  String get ui6c1f346c => 'Anfrage bereits bearbeitet';

  @override
  String get ui4896335f =>
      'Ein anderes Gerät hat sie angenommen oder abgelehnt.';

  @override
  String get ui14d643a6 => 'Annehmen fehlgeschlagen';

  @override
  String get uiae4bc148 => 'Öffne Zap und versuche es gleich noch einmal.';

  @override
  String get ui9b539395 => 'Übertragung abgeschlossen.';

  @override
  String get ui7c1c51d0 => 'Der Absender hat die Übertragung gestoppt.';

  @override
  String get ui878b22e0 =>
      'Zeitüberschreitung beim Warten auf den Fortschritt des Absenders.';

  @override
  String get uicdb373ba =>
      'Zugriff verweigert beim Lesen des Absender-Fortschritts.';

  @override
  String get ui7128e835 =>
      'Fortschritt des Absenders konnte nicht gelesen werden.';

  @override
  String ui8abd0241(String p0) {
    return 'Empfange von $p0';
  }

  @override
  String get ui38a50b10 =>
      'Deine gespeicherten Empfangseinstellungen werden verwendet.';

  @override
  String get ui1aeb17a2 => 'Eingehende Dateien';

  @override
  String get uiaf565765 => 'Eingehende Datei';

  @override
  String get ui708f6d67 => 'Nicht genügend Speicherplatz';

  @override
  String get ui9a8f1dc1 => 'Wähle einen anderen Ordner und versuche es erneut.';

  @override
  String get ui7b9999aa =>
      'Tippe auf „Wiederholen“, um mit dem Senden fortzufahren.';

  @override
  String get uie8a961bd => 'Die Originaldateien sind nicht mehr verfügbar.';

  @override
  String get ui18c6da5f =>
      'Fehlende Dateien wurden aus diesem Wiederholungsversuch entfernt.';

  @override
  String get ui8036af59 => 'Wiederholen';

  @override
  String get ui34a5f472 => 'Warte auf Annahme…';

  @override
  String get uif5910557 => 'Erneut senden';

  @override
  String get ui8d95e2ad => 'Stapel wiederholen';

  @override
  String get uia884d27c => 'Übertragungsanfrage fehlgeschlagen';

  @override
  String get ui3688ca7f => 'Tippe auf „Abbrechen“, um zu stoppen';

  @override
  String get ui6437cb8b => 'Verbindung wiederholen';

  @override
  String get uie182a7a6 => 'Direkte Verbindung ist offen.';

  @override
  String get ui5bfa2ae0 =>
      'Der Empfänger hat bestätigt, dass die Datei gespeichert wurde.';

  @override
  String ui93faae63(String p0) {
    return 'Abgebrochen von $p0.';
  }

  @override
  String get ui7cbb7401 => 'Übertragung abgebrochen.';

  @override
  String get ui9b839d1 => 'Zugriff verweigert beim Prüfen des Anfragestatus.';

  @override
  String get ui1bae747e => 'Übertragungsanfrage ist nicht mehr verfügbar';

  @override
  String get ui61753079 =>
      'Der Empfänger hat die Übertragung nicht angenommen.';

  @override
  String get ui3434c2ff => 'Dein Freund hat die Übertragung nicht angenommen.';

  @override
  String get ui3e21cc4b => 'Freund hat die Übertragung nicht angenommen';

  @override
  String get uia9b0c64 => 'Von dir abgebrochen.';

  @override
  String get uidc1b10a2 => 'Von dir abgebrochen';

  @override
  String get ui35eb80b5 => 'Übertragung abgebrochen';

  @override
  String get uif93b3e8e =>
      'Zeitüberschreitung der Verbindung. Bitte wiederholen.';

  @override
  String get uidf515d7 => 'Übertragung abbrechen?';

  @override
  String uib454ab75(String p0) {
    return 'Damit wird $p0 gestoppt und die aktuelle Sitzung beendet.';
  }

  @override
  String get ui8228f82b => 'Übertragung fortsetzen';

  @override
  String get ui5f355512 => 'Übertragung abbrechen';

  @override
  String get ui6d23bbbc => 'Übertragung wird gestoppt…';

  @override
  String get uib6e11c0e => 'Datei empfangen';

  @override
  String get ui538b10e9 => 'Öffnen';

  @override
  String get ui63890d31 => 'Im Ordner anzeigen';

  @override
  String get uia130993f => 'Eine andere Übertragung läuft gerade';

  @override
  String get ui17da6d71 =>
      'Schließe die aktuelle Übertragung ab und versuche es dann erneut.';

  @override
  String ui10380094(String p0) {
    return 'Aktuelle Sitzung: $p0';
  }

  @override
  String get ui3f5decad => 'Datei und Verlauf gelöscht';

  @override
  String get uifd4a0565 => 'Aus dem Verlauf entfernt';

  @override
  String get uia8594442 => 'Datei ist nicht mehr verfügbar';

  @override
  String get uibd78d3a1 => 'Öffnen ist auf dieser Plattform nicht verfügbar';

  @override
  String get ui7607c754 => 'Anzeigen ist auf dieser Plattform nicht verfügbar';

  @override
  String uie369b5f1(String p0) {
    return 'Gerät „$p0“ ist wieder verbunden. Fehlgeschlagene Übertragung wird fortgesetzt…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Freund „$p0“ ist online. Fehlgeschlagene Übertragung wird fortgesetzt…';
  }

  @override
  String get ui9ed8952 => 'Ausgewählte Dateien sind nicht mehr verfügbar';

  @override
  String uic2540667(String p0) {
    return '$p0 Dateien zum erneuten Senden vorbereitet';
  }

  @override
  String get uifed724f6 => 'Datei bereit. Wähle ein Ziel zum Senden.';

  @override
  String get uiba26331a => 'Stapel ist nicht mehr verfügbar';

  @override
  String get uic658d87d => 'Dateien sind nicht mehr verfügbar';

  @override
  String ui56056156(String p0) {
    return 'Erneut an $p0 senden…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 Dateien';
  }

  @override
  String get uia2a24532 => 'Datei- & Übertragungsdetails';

  @override
  String get uic6ad2d39 => 'Dateiinformationen';

  @override
  String get ui84aecf35 => 'Status auf dem Datenträger';

  @override
  String get ui789c166c => 'Lokal verfügbar';

  @override
  String get ui21b18e23 => 'Nicht auf dem Gerät';

  @override
  String get uifd6a4df1 => 'Speicherpfad';

  @override
  String get ui8f1204 => 'Übertragungsinformationen';

  @override
  String get ui61fefc0a => 'Richtung';

  @override
  String get ui1e9b3a8b => 'Gesendete Datei';

  @override
  String get uifb1b510 => 'Empfangene Datei';

  @override
  String get ui3d8e8284 => 'Gegenstelle';

  @override
  String get ui282db3b3 => 'Abgeschlossen am';

  @override
  String get ui6ed44af3 => 'Übertragungsroute';

  @override
  String get uic2fe21db => 'Sicherheit';

  @override
  String get ui5a874e8 => 'Ende-zu-Ende-verschlüsselt';

  @override
  String get uic01ba290 => 'Standardverbindung';

  @override
  String get uibd385078 => 'In die Zwischenablage kopiert';

  @override
  String get uiaf6bd13a => 'Bei Wiederverbindung automatisch fortsetzen';

  @override
  String get ui53557dd =>
      'Startet die Übertragung automatisch, sobald die Gegenstelle online ist';

  @override
  String get ui210d68ec => 'Beleg teilen';

  @override
  String get ui2514b55c => 'Datei erneut senden';

  @override
  String get ui74b93237 => 'Beleg erfolgreich exportiert';

  @override
  String get ui2094b3ad => 'Nachweis konnte nicht exportiert werden';

  @override
  String get ui500bcacd => 'Dateipfad ist ungültig';

  @override
  String get ui1acb7a85 => 'Datei konnte nicht geöffnet werden';

  @override
  String get ui8d6d2c2f => 'Öffnen der Datei fehlgeschlagen';

  @override
  String get ui59caa9be => 'Datei konnte nicht geteilt werden';

  @override
  String get ui3e890e04 => 'Öffnen in…';

  @override
  String get ui4f856dd8 => 'Teilen';

  @override
  String get uiec24245 => 'Details';

  @override
  String get uie3e47f => 'Datei existiert nicht mehr auf dem Datenträger';

  @override
  String get uiff50eb3 => 'Vorschau für diesen Dateityp nicht unterstützt';

  @override
  String get ui7beee351 => 'Dateien löschen';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 ausgewählte Übertragungen werden endgültig von diesem Gerät gelöscht und aus dem Verlauf entfernt.';
  }

  @override
  String get ui5797ea6a => 'Löschen';

  @override
  String get uie7409664 => 'Noch keine Übertragungen';

  @override
  String get uie7ed6381 =>
      'Abgeschlossene, fehlgeschlagene, abgelaufene und abgebrochene Übertragungen erscheinen hier, damit du sie schnell öffnen, erneut senden und wiederherstellen kannst.';

  @override
  String get ui3f5279c5 => 'Daten';

  @override
  String get ui9c85df05 => 'Datei öffnen';

  @override
  String get ui136a35ae => 'Details anzeigen';

  @override
  String get uib26d54ce => 'Auswählen / Sammelaktion';

  @override
  String get ui5f9ef9c3 => 'Aus dem Verlauf entfernen';

  @override
  String get uicc200e59 => 'Unbekannt';

  @override
  String get uif333e253 => 'Verschlüsselt';

  @override
  String get ui7d96597f => 'Verlauf';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 Übertragungen  •  $p1 gesendet  •  $p2 Volumen';
  }

  @override
  String get ui3813826e => 'Verlauf löschen';

  @override
  String get uic8612678 => 'Datei löschen';

  @override
  String uiea033631(String p0) {
    return '„$p0“ wird endgültig von diesem Gerät gelöscht und aus dem Verlauf entfernt.';
  }

  @override
  String get uid485938d => 'Öffnen mit…';

  @override
  String get ui1236df3e => 'Datei teilen';

  @override
  String get ui38781f66 => 'Stapel erneut senden';

  @override
  String get ui121c8c1e => 'Erneut senden';

  @override
  String get ui5d8d5261 => 'Vertrautes Gerät automatisch angenommen';

  @override
  String uid2ed9494(String p0) {
    return 'Speichern in $p0';
  }

  @override
  String uiddec938b(String p0) {
    return '$p0 wird heruntergeladen…';
  }

  @override
  String get ui7348bc60 =>
      'Ausgewähltes Gerät wird für automatischen Empfang vorbereitet.';

  @override
  String get ui1c278f46 =>
      'Das Empfängergerät hat bestätigt, dass die Datei gespeichert wurde.';

  @override
  String get uibf2605b5 =>
      'Das Empfängergerät hat sich nicht rechtzeitig verbunden.';

  @override
  String get ui7ecf7d6a => 'Zeitüberschreitung der Verbindung';

  @override
  String get ui9d6aad16 => 'Prüfe dein Netzwerk und versuche es erneut.';

  @override
  String get ui57610f00 => 'Übertragung konnte nicht abgebrochen werden';

  @override
  String get ui7a27ff7d => 'Code scannen';

  @override
  String get ui912a6556 => 'Code eingeben';

  @override
  String get ui5d7875 => 'Verbindungscode oder -link';

  @override
  String get uidb89a899 => 'Verbinden';

  @override
  String ui69e2109a(String p0) {
    return 'Senden an $p0';
  }

  @override
  String get ui213e90fa => 'Erneut versuchen';

  @override
  String get ui14f08730 => 'Manueller Code';

  @override
  String get ui87f62cb7 => 'Wird geprüft…';

  @override
  String get uicc19f4c0 => 'Mein Code';

  @override
  String get ui9662f8e6 => 'Link in die Zwischenablage kopiert';

  @override
  String get uia15f37e4 => 'Verbindungslink kopieren';

  @override
  String get ui8aa23e3f => 'Details ausblenden';

  @override
  String get uidc152062 => 'Details anzeigen';

  @override
  String get ui81adfaaa => 'Verbindungscode kopiert';

  @override
  String get ui26237259 =>
      'Der Verbindungscode muss mit „Zap://connect“ beginnen';

  @override
  String get uia726bd10 => 'Ungültiges Format des Verbindungscodes';

  @override
  String get uid1dcc966 =>
      'Im Verbindungscode fehlen erforderliche Informationen';

  @override
  String get ui1db070cf =>
      'Im Verbindungscode fehlen Nutzerinformationen. Bitte füge den vollständigen Link ein.';

  @override
  String uifeb00abc(String p0) {
    return 'Verbinde mit $p0…';
  }

  @override
  String get uidfbac333 =>
      'Gerät noch nicht registriert. Versuche es gleich noch einmal.';

  @override
  String get ui91379574 => 'Du musst angemeldet sein, um dich zu verbinden';

  @override
  String get ui70048249 => 'Verbindungscode konnte nicht verarbeitet werden';

  @override
  String get uic5358468 => 'QR-Code scannen';

  @override
  String get uida059c79 => 'Richte die Kamera auf einen Zap-QR-Code';

  @override
  String ui330fe8a5(String p0) {
    return 'An $p0 senden?';
  }

  @override
  String get ui86b3c8a8 =>
      'Prüfe vor dem Senden den Namen auf dem anderen Gerät.';

  @override
  String get ui65293d55 => 'Manuelle Verbindung';

  @override
  String get uia16fe8e4 =>
      'QR-Scannen ist auf dieser Plattform nicht verfügbar. Bitte gib den Verbindungscode manuell ein:';

  @override
  String get uicbc2fe2 => 'Verbindungscode';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Kameraberechtigung erforderlich';

  @override
  String get uid014e1bd =>
      'Der Kamerazugriff ist in den Systemeinstellungen blockiert. Öffne die Einstellungen, um ihn zu aktivieren, oder gib den Verbindungscode manuell ein.';

  @override
  String get uic55522fc =>
      'Zum Scannen von QR-Codes wird Kamerazugriff benötigt. Öffne die Einstellungen, um ihn zu aktivieren, oder gib den Verbindungscode manuell ein.';

  @override
  String get ui1336b4d6 => 'Einstellungen öffnen';

  @override
  String get ui34462 => 'Manuell eingeben';

  @override
  String get uif96641ba => 'Bitte wähle zuerst Dateien zum Teilen aus';

  @override
  String get ui79b86482 => 'Gerät in der Nähe auswählen';

  @override
  String get ui14c7dcec => 'Mit deinem Konto angemeldet';

  @override
  String ui5f6451c1(String p0) {
    return 'Gerät $p0';
  }

  @override
  String get uiad97af38 => 'Warte auf die aktive Verbindung.';

  @override
  String get uidb6dc985 => 'Stapel vom Nutzer abgebrochen.';

  @override
  String ui24e3c7be(String p0) {
    return 'Unlesbare Datei übersprungen: $p0';
  }

  @override
  String get uif5dcb0bb => 'Freund auswählen';

  @override
  String get ui6d441aba => 'Lokale Verbindung nicht verfügbar';

  @override
  String get ui9620257b =>
      'Wähle ein Gerät in der Nähe im selben WLAN oder Hotspot oder wähle „Internet“.';

  @override
  String ui6e664a47(String p0) {
    return 'Kein Nutzer mit der E-Mail-Adresse $p0 gefunden';
  }

  @override
  String get ui567eaecc => 'Übertragung vom Empfänger abgelehnt.';

  @override
  String get ui5717ee8e => 'Bei der angenommenen Anfrage fehlt das Zielgerät.';

  @override
  String get ui28765aea => 'Keine Antwort vom Empfänger.';

  @override
  String get uie1be7ddb => 'Ordner werden hier nicht unterstützt';

  @override
  String get uia55cd584 =>
      'Die Ordnerauswahl ist in den Mobil- und Desktop-Versionen verfügbar.';

  @override
  String get ui52b8bfaa => 'Ordner ist leer';

  @override
  String get uiaa3f8ce0 =>
      'Wähle einen Ordner, der Dateien zum Teilen enthält.';

  @override
  String get ui58742b43 => 'Ordner hinzugefügt';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 Dateien aus $p1 hinzugefügt.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 doppelte Dateien übersprungen';
  }

  @override
  String get ui835808fb => 'Übertragung gestartet';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 Dateien für $p1 in die Warteschlange gestellt.';
  }

  @override
  String get ui300cf4c9 =>
      'Verbinde beide Geräte mit demselben WLAN oder Hotspot oder wähle „Internet“.';

  @override
  String get uibdb86db1 => 'Zuerst Dateien auswählen';

  @override
  String get ui1d90bf8e =>
      'Wähle eine oder mehrere Dateien, bevor du ein Ziel auswählst.';

  @override
  String get ui894da8a3 => 'Du musst angemeldet sein, um Dateien zu senden';

  @override
  String get uiee3b7825 =>
      'Erneutes Senden zuletzt verwendeter Dateien ist hier nicht verfügbar';

  @override
  String get ui7898aac4 =>
      'Nutze die normale Auswahl, um Dateien im Browser auszuwählen.';

  @override
  String get uie6036a04 => 'Letzte Datei ist nicht mehr verfügbar';

  @override
  String ui4757389d(String p0) {
    return 'Wähle eine andere Datei zum Senden an $p0.';
  }

  @override
  String get uie70470ef =>
      'Wähle ein Gerät im selben WLAN oder Hotspot oder nutze „Internet“.';

  @override
  String get ui8aca607b => 'Auf diesem Gerät angenommen.';

  @override
  String get uid365c52f => 'Warte auf Verbindung…';

  @override
  String get uia83cf3e4 => 'Anmeldung erforderlich';

  @override
  String get uifc27d663 => 'Bitte melde dich an, bevor du Dateien sendest.';

  @override
  String get ui141b4d41 => 'Bestätige zuerst deine E-Mail-Adresse';

  @override
  String get ui82ed0536 =>
      'Prüfe deinen Posteingang, bestätige dein Konto und versuche es dann erneut.';

  @override
  String get uic66ecba3 =>
      'Verdrängt: maximale Anzahl aktiver Remote-Übertragungen erreicht.';

  @override
  String get ui9710b1e6 => 'Übertragung verdrängt';

  @override
  String ui222d636a(String p0) {
    return 'Limit von $p0 aktiven Remote-Übertragungen erreicht. Die älteste Übertragung wurde abgebrochen.';
  }

  @override
  String get uia20e7220 => 'Eingehende Dateianfrage';

  @override
  String get ui9396bdf6 => 'Speichern im ausgewählten Ordner.';

  @override
  String uif03a7352(String p0) {
    return 'Damit wird $p0 gestoppt und die aktuelle Verbindung entfernt.';
  }

  @override
  String get ui7a1a59cc => 'Senden an';

  @override
  String get ui792e2160 => 'Wähle einen Empfänger und dann Dateien.';

  @override
  String ui31d6d95d(String p0) {
    return 'Wähle einen Empfänger für $p0.';
  }

  @override
  String get uic627bfbe => 'Dateien ändern';

  @override
  String get ui95bc003f => 'Empfänger suchen';

  @override
  String get ui301a1bca => 'In der Nähe';

  @override
  String get ui17b9f9c => 'Meine Geräte';

  @override
  String get ui2db80312 => 'Direkter WLAN-Empfang nicht verfügbar';

  @override
  String get uif71092f2 =>
      'Dieses Gerät konnte seinen lokalen Übertragungsserver nicht starten, daher können andere Geräte nicht direkt per WLAN an es senden. Übertragungen über das Internet funktionieren weiterhin.';

  @override
  String get uid740be84 => 'Route: LAN-Socket';

  @override
  String get ui44cad7a6 => 'Über LAN auf diesem Gerät gespeichert.';

  @override
  String get uif9663874 => 'Übersprungen, weil die Datei bereits existiert.';

  @override
  String get ui2b5d3fd5 => 'Über LAN auf dem Empfängergerät gespeichert.';

  @override
  String ui32ab404a(String p0) {
    return 'LAN-Übertragung fehlgeschlagen: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Route: LAN-Socket | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Route: LAN-Socket | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Route: Nearby nativ';

  @override
  String get ui5e6f1bf1 => 'Über Nearby nativ auf diesem Gerät gespeichert.';

  @override
  String get ui2a951d42 => 'Eingehende Nearby-Datei';

  @override
  String get ui48eddaf4 =>
      'Der Empfänger hat die native Nearby-Übertragung abgelehnt.';

  @override
  String get ui69cd4420 => 'Melde dich erneut an, um Nearby zu nutzen.';

  @override
  String get ui54878ff8 =>
      'Nearby benötigt eine abgeschlossene Registrierung dieses Geräts.';

  @override
  String get uif36a7f67 =>
      'Nearby konnte nicht gestartet werden. Bitte versuche es erneut.';

  @override
  String uic06fb671(String p0) {
    return 'In der Nähe sichtbar für $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'Nearby konnte nicht gestartet werden. $p0';
  }

  @override
  String get uif0447a17 =>
      'Verbinde dich mit demselben WLAN oder Hotspot, um Lokales Teilen zu nutzen.';

  @override
  String get uic52d5021 => 'Nearby ist bereit.';

  @override
  String get ui3b79aa8 => 'Vom Empfänger abgebrochen.';

  @override
  String get ui1a22b397 =>
      'Tippe auf „Wiederholen“, um im selben lokalen Netzwerk fortzufahren.';

  @override
  String get ui584b2813 => 'Gerät in der Nähe verifizieren';

  @override
  String get uie526e4a9 => 'Code stimmt überein';

  @override
  String get uiaef49b77 => 'Nearby-Sitzung abgelaufen';

  @override
  String get ui1172895a => 'Öffne Nearby-Teilen und versuche es erneut.';

  @override
  String get uibff05de0 => 'Nearby nicht verfügbar';

  @override
  String get ui7dd1497a => 'Nearby-Übertragung wurde abgelehnt';

  @override
  String get uic48aaa77 => 'Übertragung abbrechen?';

  @override
  String get ui76e862a => 'Weitermachen';

  @override
  String get ui8f6e8163 => 'Übertragung fehlgeschlagen';

  @override
  String get ui8e848f3 =>
      'Die ausgewählte Datei konnte in dieser Sitzung nicht gelesen werden.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Direkt';

  @override
  String get uibeea5c62 => 'Relay';

  @override
  String get uic0cc603d => 'Ausgewogen';

  @override
  String get uie7f50dc1 => 'LAN-optimiert';

  @override
  String get ui55e92233 => 'Relay-optimiert';

  @override
  String get uibecb56cc =>
      'Prüfe die Übertragung auf diesem Gerät, um fortzufahren.';

  @override
  String get ui8061cac0 => 'Eingehende Übertragung';

  @override
  String ui66888157(String p0) {
    return '$p0 ist bereit zur Prüfung.';
  }

  @override
  String get uieaf9dad1 => 'Nur direkte Verbindungen';

  @override
  String get uia966d0f0 =>
      'Relay-Server sind gerade nicht erreichbar. Übertragungen nutzen direkte Verbindungen und können in restriktiven Netzwerken fehlschlagen.';

  @override
  String uid66e00f2(String p0) {
    return 'Aktion erforderlich: $p0 prüfen';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 möchte dir eine Datei senden';
  }

  @override
  String get ui7f9bd4c => 'Diese Datei konnte nicht empfangen werden';

  @override
  String get uia62c1875 => 'Diese Datei konnte nicht gesendet werden';

  @override
  String get uia4392345 => 'Wird empfangen';

  @override
  String get ui83fd00e9 => 'Wird gesendet';

  @override
  String get uie84a8faf => 'Zugestellt';

  @override
  String get uiffb5b7dd => 'Warte, bis der Empfänger speichert';

  @override
  String get ui4d2c3701 =>
      'Benachrichtigt dich, wenn dir jemand Dateien senden möchte';

  @override
  String get ui5be345b4 =>
      'Zeigt Dateien, während sie gesendet oder empfangen werden';

  @override
  String get ui1d2c3b8b => 'Abgeschlossene Übertragungen';

  @override
  String get uif92c11a3 =>
      'Benachrichtigt dich, wenn eine Übertragung fertig ist oder fehlschlägt';

  @override
  String get uiae17e2d0 => 'Live-Übertragungsstatus';

  @override
  String get ui9d70a4 => 'Zeigt aktive Übertragungen live in der Statusleiste';

  @override
  String get ui4f5a851d => 'Hintergrundübertragungen';

  @override
  String get ui8cc7feb0 =>
      'Hält Übertragungen am Laufen, während Zap im Hintergrund ist';

  @override
  String get ui682e977 => 'Weitere Updates';

  @override
  String get uid5e1cfac => 'Weitere Benachrichtigungen von Zap';

  @override
  String get ui3ecdc898 => 'Übertragung läuft';

  @override
  String get uid63ab2d5 => 'Deine Übertragung läuft im Hintergrund weiter';

  @override
  String get ui9ddc09b => 'Auf diesem Gerät gespeichert';

  @override
  String get uib3eed218 => 'Auf dem Empfängergerät gespeichert';

  @override
  String get ui7d00138b => 'Übertragung auf diesem Gerät aktiv';

  @override
  String get uie51a102 => 'Übertragung an Empfänger aktiv';

  @override
  String get ui8877d311 => 'Öffne Zap, um dieses Update zu sehen';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 möchte dir „$p1“ senden';
  }

  @override
  String get ui2ac7a3f9 => 'Empfang wird vorbereitet';

  @override
  String get uif74cf0e => 'Übertragung wird vorbereitet';

  @override
  String get uic9854ac => 'Übertragung abgelehnt';

  @override
  String get uidb2a1cea => 'Übertragung konnte nicht angenommen werden';

  @override
  String get uif7b0257e => 'Übertragung konnte nicht abgelehnt werden';

  @override
  String get ui4f748fdf => 'Übertragungsanfrage';

  @override
  String get ui183bdd3 =>
      'Öffne Zap, um das Annehmen dieser Übertragung abzuschließen.';

  @override
  String get ui85d95242 =>
      'Öffne Zap, um das Ablehnen dieser Anfrage abzuschließen.';

  @override
  String get uicc29904e =>
      'Die App konnte nicht rechtzeitig geöffnet werden. Bitte versuche erneut zu teilen.';

  @override
  String get uic5e1f8b =>
      'WLAN-Direktverbindung nicht verfügbar – Internetroute wird genutzt';

  @override
  String get ui126befb6 => 'Auto';

  @override
  String get ui8570d5 => 'Direkt erzwingen';

  @override
  String get uid8ab261d => 'Relay erzwingen';

  @override
  String get ui7a9b0017 => 'Beide behalten';

  @override
  String get ui60d134c0 => 'Vorhandene ersetzen';

  @override
  String get ui75072687 => 'Duplikat überspringen';

  @override
  String get ui3d54363b => 'Authentifizierte Verbindung bereit.';

  @override
  String get uie030dc74 => 'Zeitüberschreitung beim Test.';

  @override
  String get ui9dd9ee2a =>
      'LAN-Upload nach Start der Übertragung fehlgeschlagen';

  @override
  String get ui28b223a8 => 'Lokal';

  @override
  String get uida0f373 => 'Remote';

  @override
  String get ui96668938 =>
      'Bevorzugt eine lokale Verbindung, sonst über das Internet.';

  @override
  String get ui328845a1 =>
      'Nutze dasselbe WLAN oder denselben Hotspot. Kein Internet-Fallback.';

  @override
  String get ui2ea7ce3d =>
      'Nutze eine Internetverbindung, um ein anderes Gerät zu erreichen.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return '„$p0“ konnte nicht an $p1 gesendet werden';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return '„$p0“ konnte nicht von $p1 empfangen werden';
  }

  @override
  String get ui3352afdc => 'Ausstehend';

  @override
  String get ui383a8dc6 => 'Wartet auf Annahme';

  @override
  String get ui41d09a60 => 'Angenommen';

  @override
  String get ui30e84ec7 => 'Verbindet';

  @override
  String get uiabc58ffc => 'Wird übertragen';

  @override
  String get uif47b555d => 'Wird wiederhergestellt';

  @override
  String get uiec88aab2 => 'Abgeschlossen';

  @override
  String get ui5579c3d4 => 'Fehlgeschlagen';

  @override
  String get uia62b09bc => 'Abgebrochen';

  @override
  String get ui478d190e => 'Nicht verifiziert';

  @override
  String get uic89721e5 => 'Verifiziert';

  @override
  String get uicfc2598b => 'Verifizierung fehlgeschlagen';

  @override
  String get uife5bd142 => 'Verifizierung übersprungen';

  @override
  String get uif7f62b49 => 'Später';

  @override
  String get ui8614a9ee => 'Aktivieren';

  @override
  String get ui2e823442 => 'Empfangen';

  @override
  String get uic4e23f84 => 'QR-Code anzeigen';

  @override
  String get ui3bc0e3b7 => 'Zum Verbinden scannen';

  @override
  String get ui3dd0a1d9 =>
      'Wähle eine Datei und sende sie an ein anderes Gerät in deinem Konto.';

  @override
  String get uie13c6bd0 =>
      'Erst scannen, dann Dateien wählen, sobald ein Gerät gefunden wurde.';

  @override
  String get uic0a8e29e =>
      'Wähle eine Datei und sende sie an einen deiner Kontakte.';

  @override
  String get ui2fce5efe =>
      'Lass deine eigenen Geräte schnell scannen und verbinden.';

  @override
  String get ui90344cd2 => 'Empfang in der Nähe gestoppt';

  @override
  String get uib3e104e6 =>
      'Dieses Gerät ist im lokalen Netzwerk nicht mehr sichtbar.';

  @override
  String get uid9b1545a => 'Empfang in der Nähe aktiviert';

  @override
  String get uidb25d2e4 =>
      'Dieses Gerät ist 15 Minuten lang im selben lokalen Netzwerk sichtbar.';

  @override
  String get ui37c9f0fa => 'Internet nutzen';

  @override
  String get ui6a7bbb34 => 'Freund hinzufügen';

  @override
  String get uiaff0c27f => 'Verbindungsoptionen';

  @override
  String get uiafa6c0a3 => 'Erneut suchen';

  @override
  String get uib46dd872 => 'Für diesen Inhalt ist keine Vorschau möglich.';

  @override
  String get ui658f3664 => 'Kopieren';

  @override
  String get ui173a8def => 'Link öffnen';

  @override
  String get ui1ecc4ef9 => 'Dieser Link konnte nicht geöffnet werden.';

  @override
  String get ui6d2a6275 =>
      'Dein aktueller Entwurf wird durch diesen Text oder Link ersetzt.';

  @override
  String get uiff76963e =>
      'Dieser Inhalt konnte nicht vorbereitet werden. Bitte versuche es erneut.';

  @override
  String get ui8cffd9d1 => 'Text oder HTTP/HTTPS-Link';

  @override
  String get uif2d8afbf => 'Empfänger wählen';

  @override
  String get ui98bfff6f => 'Vorbereitung';

  @override
  String get uic9450e48 => 'Wartet';

  @override
  String get ui299ee3d4 => 'Wird verifiziert';

  @override
  String get uied8ccc73 => 'Sicherer Kanal wird vorbereitet';

  @override
  String get ui4a737cc6 => 'Warte auf Bestätigung der Gegenstelle';

  @override
  String get uib0a79728 => 'Dateien werden übertragen';

  @override
  String get uic9bf778 => 'Integritätsprüfung läuft';

  @override
  String get ui6dc68a8b => 'Beleg im Verlauf verfügbar';

  @override
  String get ui675d458e => 'Über die Aktionsschaltflächen wiederholen';

  @override
  String get ui5207cfce => 'Im Verlauf fortsetzen oder erneut senden';

  @override
  String get ui59ec076 => 'Zum Fortfahren ist ein Update erforderlich.';

  @override
  String get ui5edca568 => 'App ist auf dem neuesten Stand.';

  @override
  String get ui40c424d6 => 'Update-Status der App ist noch nicht geladen.';

  @override
  String get ui27b05f68 => 'Suche nach Updates';

  @override
  String get ui825b7695 => 'Update erforderlich';

  @override
  String get uibbbbda26 => 'Zum Aktualisieren neu starten';

  @override
  String get ui676409df => 'Update verfügbar';

  @override
  String get ui889579c => 'Update konnte nicht gestartet werden';

  @override
  String uib883fc60(String p0) {
    return 'Cloud-Funktion fehlgeschlagen (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'Zeitüberschreitung bei der Aktion. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get uia7c8539 =>
      'Netzwerk nicht verfügbar. Verbinde dich neu und versuche es erneut.';

  @override
  String get ui20fb27c9 =>
      'Speicherzugriff fehlgeschlagen. Prüfe Dateiverfügbarkeit und Berechtigungen.';

  @override
  String get ui79280c61 =>
      'Zum Fortfahren ist eine Berechtigung erforderlich. Passe die Zugriffseinstellungen an.';

  @override
  String get ui7fc42596 =>
      'Dienst vorübergehend nicht verfügbar. Versuche es in Kürze erneut.';

  @override
  String get ui73a78f5c =>
      'Zugriff verweigert. Prüfe die Kontoberechtigungen und versuche es erneut.';

  @override
  String get ui4877bc61 =>
      'Authentifizierung abgelaufen. Melde dich erneut an und versuche es noch einmal.';

  @override
  String get uib61a81f9 =>
      'Dienst nicht erreichbar. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get uibaf32f26 =>
      'Dienst derzeit nicht verfügbar. Versuche es gleich noch einmal.';

  @override
  String get uib3e407d5 =>
      'Netzwerkproblem erkannt. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get ui6a8b7280 =>
      'Dienst gerade nicht verfügbar. Versuche es in Kürze erneut.';

  @override
  String get ui4670fe76 =>
      'Ungültige Eingabe oder nicht unterstützte Daten. Bitte prüfen und erneut versuchen.';

  @override
  String get uif7eb6dc4 => 'Zeitüberschreitung';

  @override
  String get uiddf203fe => 'Updates sind in diesem Build nicht verfügbar.';

  @override
  String get ui23ca2c1c =>
      'Verwende einen Shorebird-Release-Build, um In-App-Updates zu testen.';

  @override
  String get uia96577a4 => 'App ist bereits auf dem neuesten Stand.';

  @override
  String get uib37ba663 => 'Update verfügbar.';

  @override
  String get ui2ea337a6 =>
      'Patchgröße und Download-Fortschritt werden von Shorebird noch nicht bereitgestellt.';

  @override
  String get ui429ca228 => 'Update erfolgreich heruntergeladen.';

  @override
  String ui4f0090fc(String p0) {
    return 'Patch $p0 ist bereit und wird nach dem Neustart angewendet.';
  }

  @override
  String get uia7fb6121 =>
      'Starte die App neu, um den heruntergeladenen Patch anzuwenden.';

  @override
  String get uibe6379ec =>
      'Ein heruntergeladenes Update wartet darauf, angewendet zu werden.';

  @override
  String uidd414563(String p0) {
    return 'Patch $p0 ist bereit. Starte die App neu, um das Update abzuschließen.';
  }

  @override
  String get ui2aebbf4 => 'Starte die App neu, um das Update abzuschließen.';

  @override
  String get ui910d6c54 => 'Stacktrace:';

  @override
  String get uicb4844e6 => 'Ablehnen';

  @override
  String get ui744f18ca => 'Auswahl annehmen';

  @override
  String uia8ce5bdf(String p0) {
    return 'Freier Speicher: $p0';
  }

  @override
  String get ui539307de => 'Downloads';

  @override
  String get uif8f3c436 => 'Andere Dateien';

  @override
  String get ui6749c5ea => 'Gib einen Text oder Link ein.';

  @override
  String get ui403528f5 => 'Der Text darf höchstens 64 KiB groß sein.';

  @override
  String get uibafcdd26 => 'Gib einen gültigen HTTP- oder HTTPS-Link ein.';

  @override
  String get ui93a27e55 => 'Zurücksetzen fehlgeschlagen';

  @override
  String get ui743c7de0 => 'Bitte versuche es erneut.';

  @override
  String get uib62966b7 => 'Anmeldung fehlgeschlagen';

  @override
  String get uibb5088ab => 'Erneutes Senden fehlgeschlagen';

  @override
  String get ui5a5fd5d => 'Versuche es bald erneut.';

  @override
  String get ui6dc44571 => 'Aktualisierung fehlgeschlagen';

  @override
  String get uicd97d886 => 'Registrierung fehlgeschlagen';

  @override
  String get uia57007d7 => 'Name konnte nicht aktualisiert werden';

  @override
  String get uia636709e => 'Protokolle konnten nicht gesendet werden';

  @override
  String get uiddf4f36b => 'Prüfe den Speicherzugriff und versuche es erneut.';

  @override
  String get ui68939bad => 'Protokolle konnten nicht gelöscht werden';

  @override
  String get ui96b112a1 => 'Einstellungen konnten nicht aktualisiert werden';

  @override
  String get uif74b459a => 'Blockierung konnte nicht aufgehoben werden';

  @override
  String get ui433d7a46 =>
      'Übertragungsanfrage konnte nicht angenommen werden.';

  @override
  String get uidab04c8e => 'Bitte versuche erneut abzubrechen.';

  @override
  String get ui111d6118 => 'Verlauf konnte nicht gelöscht werden';

  @override
  String get uid85891e0 => 'Element konnte nicht entfernt werden';

  @override
  String get ui37b532df => 'Erneutes Senden konnte nicht vorbereitet werden';

  @override
  String get ui659e4021 =>
      'Prüfe die Verfügbarkeit der Dateien und versuche es erneut.';

  @override
  String get ui9a1e579f => 'Remote-Übertragung fehlgeschlagen';

  @override
  String get ui43abdc9 =>
      'Prüfe Verbindung und Erreichbarkeit des Ziels und versuche es erneut.';

  @override
  String get ui4593fae8 => 'Nutzer konnte nicht ermittelt werden';

  @override
  String get ui6631dde3 =>
      'Prüfe E-Mail-Adresse und Verbindung und versuche es erneut.';

  @override
  String get ui91d68789 => 'Dateien konnten nicht ausgewählt werden';

  @override
  String get ui2194336e => 'Prüfe den Speicherzugriff und versuche es erneut.';

  @override
  String get ui939972b6 => 'Ordner konnte nicht ausgewählt werden';

  @override
  String get uif99572e0 =>
      'Prüfe die Ordnerberechtigungen und versuche es erneut.';

  @override
  String get ui6e13cbcb => 'Prüfe die Verbindung und sende erneut.';

  @override
  String get uiff9fd14e =>
      'Prüfe die Erreichbarkeit des Empfängers und versuche es erneut.';

  @override
  String get ui5f8d9a4a =>
      'Nearby-Übertragung konnte nicht gestartet werden. Versuche es erneut.';

  @override
  String get uia79b77ff =>
      'Zielgerät nicht erreichbar. Versuche es gleich noch einmal.';

  @override
  String get ui55c5943a => 'Nearby-Übertragung fehlgeschlagen';

  @override
  String get uiebb598e8 =>
      'Stelle sicher, dass beide Geräte im selben Netzwerk sind, und versuche es erneut.';

  @override
  String get ui5dd76094 =>
      'Ein unerwarteter Fehler ist aufgetreten. Das Team wurde benachrichtigt.';

  @override
  String get ui14515e31 => 'Unbekanntes Gerät';

  @override
  String get uicc810ae4 => 'Kopierten Link teilen';

  @override
  String get ui27e1123 => 'Kopierten Text teilen';

  @override
  String get ui4b0fd830 => 'Tippe auf ×, um zu schließen';

  @override
  String get uibbd12f21 => 'Direktes Teilen von Gerät zu Gerät';

  @override
  String get uib71d4612 =>
      'Wähle Fotos, Videos oder Ordner, um sie direkt an Geräte in der Nähe oder an Freunde zu senden.';

  @override
  String get uicb7a044f => 'Für Freunde sichtbar';

  @override
  String get uidbaec539 => 'Unsichtbar – tippen, um sichtbar zu werden';

  @override
  String get uia9789e95 => 'Zap-Update';

  @override
  String get ui642d8934 => 'Update-Prüfung';

  @override
  String get uiedd06259 => 'Version nicht verfügbar';

  @override
  String ui1609c444(String p0) {
    return 'Aktuelle Version: $p0';
  }

  @override
  String get ui6f2c7466 =>
      'Mit dem Fortfahren stimmst du zu und akzeptierst unsere';

  @override
  String get ui2526541f => 'Datenschutzerklärung';

  @override
  String get uid63843d4 => 'Übertragung in Lichtgeschwindigkeit';

  @override
  String get uic47c37c8 => 'Offline';

  @override
  String get uid0efcbee => 'Alle annehmen';

  @override
  String get ui60937e5e => 'Alle ablehnen';

  @override
  String get uiccc53ed6 => 'Aus Favoriten entfernen';

  @override
  String get ui7c6c19ed => 'Favorit';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Ausstehend';
  }

  @override
  String get uic197c7e2 => 'Überspringen';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Empfangsbereit';

  @override
  String get uif3e05a2c => 'Alex’ Pixel 9';

  @override
  String get ui5f1c1daf => 'Gleiches WLAN';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 Dateien · 4,8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 GB';

  @override
  String get uie427b7c => 'Ende-zu-Ende verifiziert';

  @override
  String get ui959e38be => 'Sicherheitscode:';

  @override
  String get uic02ae80 => 'Übertragungen verlassen nie dein lokales Netzwerk';

  @override
  String get ui694c5671 => '58 MB/s';

  @override
  String get uibdaa9426 => '3,2 GB von 4,5 GB';

  @override
  String get uife5eef91 => 'Noch 18 s';

  @override
  String get uia143683f =>
      'Damit werden dein Konto, dein Profil und deine Übertragungsmetadaten endgültig gelöscht. Gib DELETE ein, um die letzte Aktion freizuschalten.';

  @override
  String get ui819f3fe => 'Deine Daten';

  @override
  String get uib307f160 =>
      'Erstelle ein Paket mit deinen Kontoeinstellungen und Statistiken zu Übertragungsmetadaten.';

  @override
  String uic748bef3(String p0) {
    return 'Zuletzt angefordert $p0';
  }

  @override
  String get uib10d4f4e => 'Wenn du dein Konto löschst, gibt es kein Zurück.';

  @override
  String get uia620b366 => 'Fragen oder Datenanfragen?';

  @override
  String get ui3d2097b4 => 'Ersteinrichtung';

  @override
  String get ui32e60e16 => 'Ich mache das später fertig';

  @override
  String get uib281961f => 'Weitere Dinge zum Ausprobieren';

  @override
  String get ui603ef3f7 => 'Aktivität & Speicher';

  @override
  String get ui6a180d15 => 'Dateien verwalten';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap hat $p0 in $p1 Übertragungen bewegt.';
  }

  @override
  String get ui7ca39490 => 'Alle Systeme aktiv';

  @override
  String get ui77006e3e => 'Systemkonfiguration';

  @override
  String get ui884edc85 =>
      'Du kannst jetzt sofort Dateien senden und empfangen.';

  @override
  String get ui72bb6e29 =>
      'Erteile unten die erforderlichen Berechtigungen, um Teilen in der Nähe zu aktivieren.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 von $p1 eingerichtet';
  }

  @override
  String get ui7da450dc =>
      'Lege fest, wie Zap deine Verbindung routet, und konfiguriere eigene STUN/TURN-Server.';

  @override
  String get uie352a53a => 'In den Infobereich minimieren';

  @override
  String get uief198661 => 'App beenden';

  @override
  String get uib4bb78d9 => 'Avatar wählen';

  @override
  String get ui6e3c0713 => 'Hintergrundfarbe wählen';

  @override
  String get uif9528907 =>
      'Steuere die Systemberechtigung getrennt von den drei Benachrichtigungskategorien unten.';

  @override
  String get ui97c1cc57 =>
      'Systembenachrichtigungen sind derzeit blockiert. Diese Einstellungen gelten, sobald die Berechtigung wiederhergestellt ist.';

  @override
  String get ui83fd046f => 'Sichtbarkeit in der E-Mail-Suche';

  @override
  String get ui1fc1a882 => 'Blockierte Personen';

  @override
  String get ui4a4ae4ba => 'Derzeit ist niemand blockiert.';

  @override
  String get uic2c76cb1 => 'Bearbeiten';

  @override
  String get ui138f40b0 => 'Dateien durchsuchen';

  @override
  String get ui43efba47 => 'Wähle Fotos, Videos, Dokumente oder Archive';

  @override
  String get uif4acc73a => 'Bereit zur Zielauswahl';

  @override
  String get ui74a0ae7 => 'Stelle deine Sende-Warteschlange zusammen';

  @override
  String uid7a29917(String p0) {
    return 'Bei $p0 Dateien fehlt ein Pfad. Entferne oder ersetze sie vor dem Senden.';
  }

  @override
  String get ui13d0aec => '0 Dateien · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 bereit | $p1';
  }

  @override
  String get ui3bef723f => 'Keine Details verfügbar';

  @override
  String get ui72a02209 => 'Keine Mediendateien gefunden';

  @override
  String get ui927aaf9a => 'Video konnte nicht abgespielt werden';

  @override
  String get uibcade02b => 'Statistiken';

  @override
  String ui3826ddde(String p0) {
    return '$p0 ausgewählt';
  }

  @override
  String get ui2124c3c5 => '7-Tage-Volumen';

  @override
  String uidfa4f7c7(String p0) {
    return 'Max.: $p0';
  }

  @override
  String get uibba2a3f0 => 'Anzeigen';

  @override
  String get uiade3b28d => 'Datei und Verlauf löschen';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 Datei';
  }

  @override
  String get ui8300979f => 'Stapelübersicht';

  @override
  String get uiee83229e => 'Übertragungsübersicht';

  @override
  String get uic5f11e28 => 'Übertragung erfolgreich';

  @override
  String get ui1b927d2 => 'Gesendet an:';

  @override
  String get ui72ad2498 => 'Empfangen von:';

  @override
  String get uib4a5eeab => 'Kamerascan nicht verfügbar';

  @override
  String get ui4bc33d06 =>
      'Gib den auf dem anderen Gerät angezeigten Verbindungscode ein, um zu koppeln und deine Dateien zu senden.';

  @override
  String get ui21350d43 => 'Verbindung hergestellt';

  @override
  String get uicba1427f => 'Verbindungs-QR wird gescannt…';

  @override
  String get uid781bc61 => 'Dein Code kann noch nicht angezeigt werden';

  @override
  String get ui9391d555 =>
      'Einrichtung dieses Geräts wird abgeschlossen. Versuche es gleich noch einmal.';

  @override
  String get ui90a7e9cd =>
      'Melde dich bei Zap an, damit Geräte in der Nähe überprüfen können, dass du es wirklich bist.';

  @override
  String ui7d564449(String p0) {
    return 'Gerät: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Nutzer: $p0';
  }

  @override
  String get uifd349395 => 'Derzeit sind keine Geräte in der Nähe verfügbar';

  @override
  String get ui5808e843 => 'Lokal in der Nähe';

  @override
  String get ui5c29b1fb => 'Keine Freunde gefunden';

  @override
  String ui1cae4d3b(String p0) {
    return 'Automatisch von $p0 angenommen – Übertragung startet';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Vergleiche diesen Code vor dem Senden mit $p0.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Bitte $p0, diesen Code zu bestätigen, bevor du Dateien empfängst.';
  }

  @override
  String ui4289de6b(String p0) {
    return '$p0 jetzt stoppen? Teildaten werden entfernt und die Übertragung wird nicht fortgesetzt.';
  }

  @override
  String get uif174705b => 'Statusleisten-Updates aktivieren';

  @override
  String get ui1d350ed9 =>
      'Sieh den Übertragungsfortschritt in Echtzeit direkt im Statusleisten-Chip und in laufenden Benachrichtigungen.';

  @override
  String get ui4da23db0 => 'Erst Empfänger wählen, dann Dateien';

  @override
  String get uib7833b1d =>
      'Wähle zuerst Dateien und dann, wohin sie gesendet werden.';

  @override
  String get ui5ba40b6c =>
      'Lege fest, wie andere Geräte Dateien an dieses Gerät senden sollen.';

  @override
  String get ui9a76fea7 => 'Aktive Übertragungen';

  @override
  String get ui4e66f4c5 => 'Keine Empfänger verfügbar';

  @override
  String get ui18f82bd3 =>
      'Verbinde beide Geräte mit demselben WLAN oder Hotspot und öffne Zap. Der lokale Modus nutzt kein Internet als Fallback.';

  @override
  String get uid3ffc33f =>
      'Verbinde beide Geräte mit dem Internet und öffne Zap. Füge einen Freund hinzu oder scanne seinen QR-Code, um dich zu verbinden.';

  @override
  String get ui76d1b7d7 =>
      'Öffne Zap auf einem anderen Gerät. Nutze dasselbe WLAN für eine lokale Verbindung oder füge einen Freund hinzu, um über das Internet zu senden.';

  @override
  String get ui8fd4cc07 => 'Letzte Aktivität';

  @override
  String get uia475d9f3 => 'Alle anzeigen';

  @override
  String get ui1b4eb2a => 'Automatisch (empfohlen)';

  @override
  String get ui3e142d5e => 'Text';

  @override
  String get ui8e08e589 => 'Link';

  @override
  String ui7e289577(String p0, String p1) {
    return 'Datei $p0 von $p1';
  }

  @override
  String get uide98eb3e => 'Dieser Bildschirm konnte nicht angezeigt werden:';

  @override
  String get uif1c67ab1 => 'Speichern in';

  @override
  String get uief87c8fb => 'Wenn eine Datei bereits existiert';

  @override
  String get uic6e4fcbf =>
      'Künftige Anfragen nutzen deinen gespeicherten Ordner und deine Duplikat-Regel.';

  @override
  String ui3f51462b(String p0) {
    return 'Ausgewählte Größe: $p0';
  }

  @override
  String get ui823681e8 => 'Zu empfangende Dateien';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 ausgewählt';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 Dateien · $p1';
  }

  @override
  String get ui52f50eae => 'Start';

  @override
  String get ui6de87ae9 => 'Schwach';

  @override
  String get ui82fa0d53 => 'Mittel';

  @override
  String get ui7a8c7df8 => 'Gut';

  @override
  String get uidad409a => 'Stark';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Warmes helles Pergament-Design';

  @override
  String get ui55e3ba2f => 'Tiefes dunkles Anthrazit-Design';

  @override
  String get uif6fe6860 => 'Reines OLED-Schwarz';

  @override
  String get ui6a4179d8 => 'Keine zusätzliche Berechtigung nötig';

  @override
  String get ui3966b4e5 =>
      'Dieses Gerät kann Zap-Benachrichtigungen ohne separate Abfrage anzeigen.';

  @override
  String get ui59a6ebea => 'Benachrichtigungen sind an';

  @override
  String get uiab0ffc47 =>
      'Übertragungsbenachrichtigungen sind auf diesem Gerät aktiviert.';

  @override
  String get uibdb15edc => 'Benachrichtigungen sind aus';

  @override
  String get ui81aead6b =>
      'Schalte sie ein, um Übertragungsanfragen und Fortschrittsmeldungen zu erhalten.';

  @override
  String get ui3fe0ca70 => 'In den Systemeinstellungen blockiert';

  @override
  String get uiea76c8ab =>
      'Öffne die Systemeinstellungen, um Benachrichtigungen wieder zu aktivieren.';

  @override
  String get ui79d04770 => 'Verlauf anzeigen';

  @override
  String get ui4e4885ac => 'Beleg anzeigen';

  @override
  String get ui5353e207 => 'Zap-Übertragung';

  @override
  String get uid48ce16f => 'Empfang wird vorbereitet…';

  @override
  String get uid6a53243 => 'Aktion auf diesem Gerät erforderlich';

  @override
  String get ui67dde974 => 'Eingehende Anfrage';

  @override
  String get ui444dd63a => 'Senden wird vorbereitet';

  @override
  String get ui349f4172 => 'Ausgehende Übertragung';

  @override
  String get uie6cbf045 => 'Verbinde mit Absender';

  @override
  String get ui980aa8d3 => 'Verbinde mit Empfänger';

  @override
  String get ui1c282c33 => 'Angenommen. Warte auf Absender';

  @override
  String get ui92a54e06 => 'Warte auf Freigabe';

  @override
  String get ui38be57e4 => 'Empfange auf diesem Gerät';

  @override
  String get ui5d93a339 => 'Sende an Empfänger';

  @override
  String get ui6e0a640c => 'Empfang wird fortgesetzt';

  @override
  String get uif4f6d601 => 'Senden wird fortgesetzt';

  @override
  String get uid285f18e => 'Speichere auf diesem Gerät';

  @override
  String get uia613a292 => 'Warte auf Speicherbestätigung des Empfängers';

  @override
  String get ui652ef2f5 => 'Empfang wird abgeschlossen';

  @override
  String get ui4a9494b6 => 'Senden wird abgeschlossen';

  @override
  String get ui699ef19 => 'Übertragung abgeschlossen';

  @override
  String get ui36df4431 => 'Vorhandene Datei auf diesem Gerät behalten';

  @override
  String get ui3bd2fc46 => 'Empfänger hat die vorhandene Datei behalten';

  @override
  String get uia5d944ca => 'Übertragung übersprungen';

  @override
  String get uia16b60bf => 'Konnte nicht auf diesem Gerät gespeichert werden';

  @override
  String get ui1cd10190 => 'Empfänger konnte die Datei nicht speichern';

  @override
  String get ui5290260f => 'Übertragung gestoppt';

  @override
  String get uid95075eb => 'Übertragungsstatus';

  @override
  String get ui9e437c74 => 'In Warteschlange';

  @override
  String get ui86e0e3ee => 'Wird abgeschlossen';

  @override
  String get uiSidebarExpand => 'Seitenleiste ausklappen';

  @override
  String get uiSidebarCollapse => 'Seitenleiste einklappen';

  @override
  String get uiManageSavedDevice => 'Gespeichertes Gerät verwalten';

  @override
  String get uiRemoveSavedDevice => 'Gespeichertes Gerät entfernen';

  @override
  String uiQueuePosition(String p0) {
    return 'Warteschlange Nr. $p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'Verbindungsart';

  @override
  String get ui4b91d34b => 'Stattdessen Internet nutzen';

  @override
  String get uic5f1f3fb =>
      'In der Nähe, wenn möglich, sonst über das Internet.';

  @override
  String get ui982b5338 =>
      'Nur dasselbe WLAN oder derselbe Hotspot. Kein Internet nötig.';

  @override
  String get ui1b5b590f => 'Funktioniert überall, wo beide Geräte online sind.';

  @override
  String get uie99bd022 => 'Suche nach Geräten…';

  @override
  String get uie3f24339 =>
      'Öffne Zap auf deinem anderen Gerät oder füge einen Freund hinzu.';

  @override
  String get uife31b3f8 =>
      'Öffne Zap auf einem Gerät im selben WLAN oder Hotspot.';

  @override
  String get ui13820c38 =>
      'Füge einen Freund hinzu oder scanne seinen QR-Code, um dich zu verbinden.';

  @override
  String get uifd8a0849 =>
      'Alles, was du sendest oder empfängst, erscheint hier.';

  @override
  String uif61870e7(String p0) {
    return '$p0 Übertragungen laufen';
  }

  @override
  String get ui502b7d7a => 'Lass Zap geöffnet, bis das fertig ist';

  @override
  String get ui1aed6aaa =>
      'iOS pausiert Übertragungen etwa 30 Sekunden, nachdem du die App verlässt.';

  @override
  String get ui5d0f1e01 => 'Dateien zum Senden ablegen';

  @override
  String get ui32d7a557 => 'Übersprungen';

  @override
  String get uif050c067 => 'Abgelehnt';

  @override
  String get uid29421ef => 'Keine Treffer';

  @override
  String get uic7dd223e => 'Nichts passt zu deiner Suche oder deinen Filtern.';

  @override
  String get ui240d53c9 => 'Filter zurücksetzen';

  @override
  String get ui4c107cc7 => 'Ältere Übertragungen werden durchsucht…';

  @override
  String get uie7c0775e => 'Heute';

  @override
  String get ui93ae68c7 => 'Gestern';

  @override
  String get uif0a1b2c3 => 'Ordner zum Teilen auswählen';

  @override
  String ui3c9d5e71(String p0) {
    return '$p0 unlesbare(s) Element(e) übersprungen';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Ordner wird gescannt… $p0 Dateien';
  }

  @override
  String get uid4e6f803 =>
      'Teile über das Internet mit deinen Geräten und Freunden.';

  @override
  String get uiSenderCancelled => 'Absender hat abgebrochen';

  @override
  String get uiChooseReceiveFolder =>
      'Wähle, wo empfangene Dateien gespeichert werden';

  @override
  String get uiVerifyEmailPending =>
      'Noch nicht bestätigt. Öffne den Link in der E-Mail, die wir dir gesendet haben, und prüfe dann erneut. Das kann eine Minute dauern – sieh auch im Spam-Ordner nach.';

  @override
  String get uiVerifyEmailWrongAddress => 'Falsche Adresse?';

  @override
  String get uiVerifyEmailUseDifferent => 'Andere E-Mail-Adresse verwenden';

  @override
  String get uiTransferSendingNow => 'Wird gesendet…';

  @override
  String get uiTransferReceivingNow => 'Wird empfangen…';

  @override
  String get uiTransferSending => 'Wird gesendet';

  @override
  String get uiTransferReceiving => 'Wird empfangen';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Noch etwa $p0';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'An $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'Von $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Warte auf Absender';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Warte, bis $p0 sendet';
  }

  @override
  String get uiTransferFailedSendHint =>
      'Die Verbindung brach ab, bevor diese Datei fertig war. Du kannst sie im Verlauf erneut senden.';

  @override
  String get uiTransferFailedReceiveHint =>
      'Die Verbindung brach ab, bevor diese Datei fertig war. Bitte den Absender, sie erneut zu senden.';

  @override
  String get uiTargetNearbyDevice => 'Gerät in der Nähe';

  @override
  String get uiTargetOnYourNetwork => 'In deinem Netzwerk';

  @override
  String get uiTargetCloseBy => 'In der Nähe';

  @override
  String get uiTargetOpenZapOnDevice => 'Öffne Zap auf diesem Gerät';

  @override
  String get uiTargetOnYourWifi => 'In deinem WLAN';

  @override
  String get uiTargetNotFoundNearby => 'Noch nicht in der Nähe gefunden';

  @override
  String get uiTargetOverInternet => 'Über das Internet';

  @override
  String get uiTargetOfflineRequest => 'Offline · erhält eine Anfrage';

  @override
  String get uiTargetFriendFallback => 'Freund';

  @override
  String get uiTargetRoleMyDevice => 'Mein Gerät';

  @override
  String get uiTargetAvailable => 'Verfügbar';

  @override
  String get uiModeAutoSummary =>
      'Verbindet automatisch: in der Nähe, wenn möglich, sonst über das Internet.';

  @override
  String get uiHotspotHelpLink => 'Kein WLAN? Nutze einen Hotspot';

  @override
  String get uiHotspotHelpTitle => 'Ohne WLAN teilen';

  @override
  String get uiHotspotHelpIntro =>
      'Der Hotspot eines Handys kann das Netzwerk sein. Zap sendet dann direkt zwischen den beiden Geräten.';

  @override
  String get uiHotspotStepTurnOn =>
      'Schalte auf einem Handy in den Einstellungen den mobilen Hotspot ein.';

  @override
  String get uiHotspotStepJoin =>
      'Verbinde das andere Gerät mit dem WLAN dieses Hotspots.';

  @override
  String get uiHotspotStepOpen =>
      'Öffne Zap auf beiden. Das andere Gerät erscheint unter „In der Nähe“.';

  @override
  String get uiHotspotHelpNoData =>
      'So gesendete Dateien verbrauchen kein mobiles Datenvolumen.';

  @override
  String get uiHotspotHelpDone => 'Verstanden';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Niemand passt zu „$p0“';
  }

  @override
  String get uiFileCountOne => '1 Datei';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 Dateien';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 Datei für $p0 in die Warteschlange gestellt.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 Datei aus $p0 hinzugefügt.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 doppelte Datei übersprungen';

  @override
  String get uiMissingPathOne =>
      'Bei 1 Datei fehlt ein Pfad. Entferne oder ersetze sie vor dem Senden.';

  @override
  String get uiPickerNoOneYet => 'Noch niemand zum Senden da';

  @override
  String get uiSelectionDirectPicks => 'Ausgewählte Dateien';

  @override
  String get uiSelectionRootFolder => 'Oberster Ordner';

  @override
  String get uiCancelAll => 'Alle abbrechen';

  @override
  String get uiCancelAllTitle => 'Alle Übertragungen abbrechen?';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 laufende Übertragungen werden gestoppt.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 von $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Freunde können über das Internet bis zu $p0 pro Sendung empfangen. Deine eigenen Geräte schaffen mehr.';
  }

  @override
  String get uiDropToAddFiles => 'Zum Hinzufügen ablegen';

  @override
  String get uiBrowseOrDropFiles =>
      'Dateien hier ablegen oder Fotos, Videos, Dokumente oder Archive auswählen';

  @override
  String get uiUndo => 'Rückgängig';

  @override
  String get uiSelectionClearedOne => '1 Datei aus deiner Auswahl entfernt';

  @override
  String uiSelectionClearedMany(String p0) {
    return '$p0 Dateien aus deiner Auswahl entfernt';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 s';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 Min.';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 Std.';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 neu';
  }

  @override
  String get uiSignOut => 'Abmelden';

  @override
  String get uiHandleRules =>
      'Benutzernamen dürfen nur Buchstaben, Zahlen und Unterstriche enthalten (3-20 Zeichen)';

  @override
  String get uiHandleAvailable => 'Verfügbar';

  @override
  String get uiHandleTaken => 'Dieser Name ist bereits vergeben';

  @override
  String get uiHandleCheckFailed =>
      'Verfügbarkeit konnte nicht geprüft werden. Versuche es erneut.';

  @override
  String get uiRestartApp => 'App neu starten';

  @override
  String get uiZapUser => 'Zap-Nutzer';

  @override
  String get uiSetupFilesReady => 'Die Dateiauswahl ist bereit.';

  @override
  String get uiSetupNoSetupNeeded => 'Keine Einrichtung nötig';

  @override
  String get uiSetupCameraWeb =>
      'Dein Browser fragt beim Scannen nach Kamerazugriff.';

  @override
  String get uiSetupCameraReady => 'Sieht schon offiziell aus!';

  @override
  String get uiSetupNearbyTitle => 'Teilen in der Nähe';

  @override
  String get uiSetupNearbyReady => 'Zap kann Handys in deiner Nähe finden.';

  @override
  String get uiSetupNotificationsReady => 'Übertragungshinweise aktiviert!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 Sek.';
  }

  @override
  String get uiChecklistAllActive => 'Alles aktiv!';

  @override
  String get uiChecklistHalfway => 'Mehr als die Hälfte geschafft!';

  @override
  String get uiChecklistGreatStart => 'Guter Anfang! Weiter so.';

  @override
  String get uiChecklistAlreadyDone => 'Bereits erledigt';

  @override
  String get uiSaveFolderIos =>
      'Speichern im Dokumente-Ordner der App (von iOS verwaltet)';

  @override
  String get uiSaveFolderAndroid =>
      'Speichern in Downloads/Zap (von Android verwaltet)';

  @override
  String get uiChooseDefaultReceiveFolder => 'Standard-Empfangsordner wählen';

  @override
  String get uiSaveFolderWeb => 'Downloads speichert dein Browser.';

  @override
  String get uiAnalyticsTitle => 'Hilf uns, das Produkt zu verbessern';

  @override
  String get uiAnalyticsSubtitle =>
      'Anonyme Verbindungs- und Leistungsdaten teilen';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Update-Einstellung konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get uiDiscoveryOn =>
      'Andere können dich jetzt über deinen Benutzernamen finden';

  @override
  String get uiDiscoveryOff => 'Suche über den Benutzernamen ausgeschaltet';

  @override
  String get uiVisibilityUpdated => 'Sichtbarkeit aktualisiert';

  @override
  String get uiFriendRequestsOn => 'Freundschaftsanfragen eingeschaltet';

  @override
  String get uiFriendRequestsOff => 'Freundschaftsanfragen ausgeschaltet';

  @override
  String get uiPresenceOnline => 'Freunde sehen dich als online';

  @override
  String get uiPresenceOffline => 'Du erscheinst jetzt offline';

  @override
  String get uiTurnOnNotifications => 'Mitteilungen einschalten';

  @override
  String get uiOpenSystemSettings => 'Systemeinstellungen öffnen';

  @override
  String get uiNoDevicesFound => 'Keine Geräte gefunden';

  @override
  String get uiFriendRequestSent => 'Anfrage gesendet';

  @override
  String get uiFriendRequestReceived => 'Anfrage erhalten';

  @override
  String get uiNoPendingRequests => 'Keine offenen Anfragen';

  @override
  String get uiNoPendingRequestsBody => 'Neue Anfragen erscheinen hier.';

  @override
  String get uiAddFirstFriend => 'Füge deinen ersten Freund hinzu';

  @override
  String get uiAddFirstFriendBody =>
      'Teile Dateien über das Internet mit Menschen, denen du vertraust.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Eingehende Anfrage • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Gespeichertes Gerät entfernen?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return '„$p0“ aus deiner Geräteliste entfernen? Es erscheint wieder, wenn du Zap auf diesem Gerät öffnest.\n\nZuletzt aktiv: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Gespeichertes Gerät entfernt';

  @override
  String get uiRemoveDeviceFailed =>
      'Gerät konnte nicht entfernt werden. Bitte versuche es erneut.';

  @override
  String uiSentToPeer(String p0) {
    return 'An $p0 gesendet';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Von $p0 empfangen';
  }

  @override
  String get uiDismissPreview => 'Vorschau schließen';

  @override
  String get uiCategoryMusicAudio => 'Musik & Audio';

  @override
  String get uiCategoryDocuments => 'Dokumente';

  @override
  String get uiCategoryArchives => 'Archive';

  @override
  String get uiTransferWasCancelled => 'Die Übertragung wurde abgebrochen.';

  @override
  String get uiTransferFailedToComplete =>
      'Die Übertragung konnte nicht abgeschlossen werden.';

  @override
  String get uiInvalidQrCode => 'Ungültiger QR-Code';

  @override
  String get uiFileSendFailed => 'Senden der Datei fehlgeschlagen';

  @override
  String get uiNoNotificationsYet => 'Noch keine Mitteilungen';

  @override
  String get uiNoNotificationsBody =>
      'Übertragungen und Freundschaftsanfragen erscheinen hier.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0 an';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0 aus';
  }

  @override
  String get uiGreetingAnonymous => 'Hallo';

  @override
  String uiGreetingNamed(String p0) {
    return 'Hallo, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap konnte nicht auf den sicheren Schlüsselbund zugreifen. Installiere den neuesten Mac-Build und erlaube den Zugriff auf den macOS-Schlüsselbund, wenn du gefragt wirst.';

  @override
  String get uiDesktopUpdateTitle => 'App-Updates';

  @override
  String get uiDesktopUpdatePreference => 'Update-Einstellung';

  @override
  String get uiDesktopUpdateManual => 'Nur manuell prüfen';

  @override
  String get uiDesktopUpdateNotify => 'Beim Start benachrichtigen';

  @override
  String get uiDesktopUpdateAutomatic => 'Beim Start automatisch installieren';

  @override
  String get uiDesktopUpdateCheck => 'Nach Updates suchen';

  @override
  String get uiDesktopUpdateInstall => 'Installieren und neu starten';

  @override
  String get uiDesktopUpdateCancel => 'Ausstehendes Update abbrechen';

  @override
  String get uiDesktopUpdateDescription =>
      'Die Prüfung wiederholt sich alle 6 Stunden, solange Zap läuft. Updates warten, bis laufende Übertragungen fertig sind.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap prüft nur, wenn du „Nach Updates suchen“ wählst. Die Installation wartet, bis laufende Übertragungen fertig sind.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Updates sind in diesem Build nicht verfügbar. Installiere eine offizielle Version.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Ein Zap-Update ist verfügbar';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 ist bereit. Öffne Einstellungen → App-Updates, um es zu installieren.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Prüfe, wann es dir passt.';

  @override
  String get uiDesktopUpdateChecking => 'Suche nach Updates…';

  @override
  String get uiDesktopUpdateCurrent => 'Du hast die neueste Version.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'Version $p0 ist verfügbar.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Update wird geladen… $p0 %';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Update geladen. Warte auf das Ende der Übertragungen, bevor neu gestartet wird.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Update wird installiert. Zap öffnet sich wieder…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Verschiebe Zap in einen beschreibbaren Programme-Ordner und versuche das Update erneut.';

  @override
  String get uiDesktopUpdateFailed =>
      'Das Update konnte nicht abgeschlossen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get uiChecklistGetStarted => 'Lass uns loslegen!';

  @override
  String get uiThemeMatchDevice => 'Wie Gerät';

  @override
  String get uiThemeMatchDeviceHint => 'Hell oder dunkel, wie auf deinem Gerät';

  @override
  String get uiLanguageMatchDevice => 'Gerätesprache';

  @override
  String get uiRiskyFilesWarning =>
      'Manche Dateien können Code auf deinem Gerät ausführen (z. B. .apk oder .exe). Nimm sie nur an, wenn du dem Absender vertraust.';

  @override
  String uiTransferFromSender(String p0) {
    return 'Von $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Immer von $p0 annehmen';
  }

  @override
  String get uiSomeone => 'Jemand';

  @override
  String get uiThisFriend => 'dieser Freund';

  @override
  String get uiDeclineFailed => 'Anfrage konnte nicht abgelehnt werden';

  @override
  String get uiShareUsageDataTitle => 'Nutzungsdaten teilen?';

  @override
  String get uiShareUsageDataBody =>
      'Anonyme Absturzberichte und Nutzungsstatistiken helfen uns, Fehler zu beheben. Deine Dateien sind nie enthalten. Du kannst das jederzeit in den Einstellungen ändern.';

  @override
  String get uiNotNow => 'Nicht jetzt';

  @override
  String get uiAllow => 'Erlauben';

  @override
  String get uiOpenWithDefaultApp => 'Mit Standard-App öffnen';

  @override
  String get uiSendWithAnotherApp => 'Mit anderer App senden';

  @override
  String get uiSendRequest => 'Anfrage senden';

  @override
  String get uiResendMessageCopied =>
      'Nachricht kopiert. Füge sie beim Absender ein.';

  @override
  String get uiCopyResendRequest => 'Anfrage zum erneuten Senden kopieren';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, „$p1“ ist bei mir nicht vollständig angekommen. Kannst du es noch einmal senden? Zap macht dort weiter, wo es aufgehört hat.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '„$p0“ ist bei mir nicht vollständig angekommen. Kannst du es noch einmal senden? Zap macht dort weiter, wo es aufgehört hat.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Bitte $p0, es erneut zu senden.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'Die Verbindung wurde unterbrochen, bevor diese Datei fertig war.';

  @override
  String get uiStalled => 'Stockt';

  @override
  String get uiCalculating => 'Wird berechnet…';

  @override
  String get uiBulkRemovedOne => '1 aus dem Verlauf entfernt';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 aus dem Verlauf entfernt';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 entfernt, $p1 fehlgeschlagen';
  }

  @override
  String get uiBulkSkippedOne =>
      '1 übersprungen: Datei nicht mehr auf diesem Gerät';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 übersprungen: Dateien nicht mehr auf diesem Gerät';
  }

  @override
  String get uiSearchHistory => 'Verlauf durchsuchen';

  @override
  String get uiSharedStat => 'Geteilt';

  @override
  String get uiFileKindImage => 'Bild';

  @override
  String get uiFileKindVideo => 'Video';

  @override
  String get uiFileKindDocument => 'Dokument';

  @override
  String get uiFileKindArchive => 'Archiv';

  @override
  String get uiFileKindFile => 'Datei';

  @override
  String get uiSelect => 'Auswählen';

  @override
  String get uiReview => 'Prüfen';

  @override
  String get uiWaitingForYourDecision => 'Wartet auf deine Entscheidung';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Lokale Verbindung nicht verfügbar. Wähle ein Gerät in der Nähe im selben WLAN oder nutze das Internet.';

  @override
  String get uiCouldNotSignOut =>
      'Abmeldung nicht möglich. Versuche es erneut.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Dieser Code enthält nur eine ID. Bitte die Person, ihren @Handle zu teilen, und such hier danach.';

  @override
  String get uiAddFriendScanMismatch =>
      'Diese Person passt nicht zum gescannten Code. Es wurde keine Anfrage gesendet.';

  @override
  String uiAddPersonTitle(String p0) {
    return '$p0 hinzufügen?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap sendet eine Freundschaftsanfrage. Prüfe, ob es die richtige Person ist.';

  @override
  String get uiFriendCodeScanHint =>
      'Das ist ein Freundescode. Nutze „Personen finden“, um Freunde hinzuzufügen.';

  @override
  String get uiTorchOff => 'Taschenlampe ausschalten';

  @override
  String get uiTorchOn => 'Taschenlampe einschalten';

  @override
  String get uiShareConnectionLink => 'Verbindungslink teilen';

  @override
  String get uiQrConnectLabel => 'QR-Code zum Verbinden mit diesem Gerät';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Über $p0: Sende per WLAN oder in der Nähe, sonst schlägt die Übertragung über das Internet fehl.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Nicht genug Speicherplatz in $p0: Wähle einen anderen Ordner.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Speichern in $p0 nicht möglich: Wähle einen anderen Ordner.';
  }

  @override
  String get uiYou => 'Du';

  @override
  String get uiAdd => 'Hinzufügen';

  @override
  String get uiYourEmail => 'deine E-Mail-Adresse';

  @override
  String get uiAboutLegalese => '© 2026 Zap-Autoren';

  @override
  String get uiDeleteConfirmPhrase => 'LÖSCHEN';

  @override
  String uiTypePhrase(String p0) {
    return '$p0 eingeben';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Damit werden dein Konto, dein Profil und deine Übertragungsmetadaten endgültig gelöscht. Gib $p0 ein, um die letzte Aktion freizuschalten.';
  }
}
