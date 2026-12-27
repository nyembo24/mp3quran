import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Rappel hebdomadaire : chaque vendredi à 11h00 (heure locale du téléphone),
/// une notification locale invite à lire la sourate Al-Kahf (La Caverne, n°18).
///
/// Tout fonctionne hors ligne : la notification est planifiée sur l'appareil,
/// sans serveur. Sur Android, elle est replanifiée après un redémarrage
/// grâce au récepteur déclaré dans AndroidManifest.xml.
class RappelVendredi {
  RappelVendredi._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Identifiant fixe : replanifier remplace l'ancienne notification.
  static const int _idNotification = 18;

  /// Numéro de la sourate Al-Kahf, transmis dans la notification.
  static const int sourateAlKahf = 18;

  static const int _heure = 11;
  static const int _minute = 0;

  static const String _canalId = 'rappel_vendredi';
  static const String _canalNom = 'Rappel du vendredi';
  static const String _canalDescription =
      'Rappel hebdomadaire pour lire la sourate Al-Kahf le vendredi';

  static const String _titre = "C'est vendredi : sourate Al-Kahf";
  static const String _texte = 'Prenez un moment pour lire la sourate '
      "Al-Kahf (La Caverne, n°18). Touchez pour l'écouter.";

  /// Sourate à ouvrir après un appui sur la notification.
  /// La page d'accueil l'écoute et la remet à null une fois ouverte.
  static final ValueNotifier<int?> sourateDemandee = ValueNotifier<int?>(null);

  static bool _initialise = false;

  /// Les notifications planifiées ne sont gérées que sur Android et iOS.
  static bool get _plateformeSupportee =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// À appeler une fois au démarrage, avant runApp.
  /// N'empêche jamais l'application de démarrer en cas d'erreur.
  static Future<void> initialiser() async {
    if (!_plateformeSupportee || _initialise) return;
    try {
      await _configurerFuseauHoraire();

      const parametres = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // La permission est demandée plus tard, depuis la page d'accueil.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(
        settings: parametres,
        onDidReceiveNotificationResponse: (reponse) =>
            _traiterPayload(reponse.payload),
      );
      _initialise = true;

      // L'application a-t-elle été ouverte par un appui sur la notification ?
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp ?? false) {
        _traiterPayload(details?.notificationResponse?.payload);
      }

      // Replanifié à chaque lancement : suit un changement de fuseau horaire.
      await planifier();
    } catch (e) {
      debugPrint('RappelVendredi : initialisation impossible ($e)');
    }
  }

  /// Demande l'autorisation d'afficher des notifications
  /// (Android 13 et plus, iOS). Sans effet si elle est déjà accordée.
  static Future<void> demanderPermission() async {
    if (!_plateformeSupportee || !_initialise) return;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (e) {
      debugPrint('RappelVendredi : demande de permission impossible ($e)');
    }
  }

  /// Planifie (ou replanifie) la notification de chaque vendredi à 11h00.
  static Future<void> planifier() async {
    if (!_plateformeSupportee || !_initialise) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _canalId,
        _canalNom,
        channelDescription: _canalDescription,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(_texte),
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: _idNotification,
      title: _titre,
      body: _texte,
      scheduledDate: _prochainVendredi(),
      notificationDetails: details,
      androidScheduleMode: await _modeAndroid(),
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: '$sourateAlKahf',
    );
  }

  /// Renvoie la sourate demandée et la remet à null, ou null s'il n'y en a pas.
  static int? prendreSourateDemandee() {
    final numero = sourateDemandee.value;
    sourateDemandee.value = null;
    return numero;
  }

  static void _traiterPayload(String? payload) {
    final numero = int.tryParse(payload ?? '');
    if (numero != null && numero >= 1 && numero <= 114) {
      sourateDemandee.value = numero;
    }
  }

  /// Heure exacte si Android l'autorise, sinon heure approximative
  /// (Android peut alors décaler légèrement la notification).
  static Future<AndroidScheduleMode> _modeAndroid() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final exactAutorise = await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.canScheduleExactNotifications() ??
        false;
    return exactAutorise
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Prochain vendredi à 11h00, heure locale du téléphone.
  static tz.TZDateTime _prochainVendredi() {
    final maintenant = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(tz.local, maintenant.year, maintenant.month,
        maintenant.day, _heure, _minute);
    while (date.weekday != DateTime.friday || !date.isAfter(maintenant)) {
      date = date.add(const Duration(days: 1));
      // Recaler sur 11h00 au cas où un changement d'heure a décalé la date.
      date = tz.TZDateTime(
          tz.local, date.year, date.month, date.day, _heure, _minute);
    }
    return date;
  }

  /// Règle le fuseau horaire de référence sur celui du téléphone.
  static Future<void> _configurerFuseauHoraire() async {
    tz.initializeTimeZones();
    try {
      final fuseau = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(fuseau.identifier));
    } catch (_) {
      // Fuseau inconnu : on se rabat sur le décalage horaire actuel.
      final offset = DateTime.now().timeZoneOffset;
      if (offset.inMinutes % 60 == 0) {
        final heures = offset.inHours;
        // Les zones Etc/GMT ont un signe inversé (UTC+2 = Etc/GMT-2).
        final nom = heures == 0
            ? 'Etc/GMT'
            : 'Etc/GMT${heures > 0 ? '-' : '+'}${heures.abs()}';
        tz.setLocalLocation(tz.getLocation(nom));
      }
    }
  }
}
