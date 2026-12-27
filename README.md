# MP3 Quran

Application mobile Flutter pour écouter les 114 sourates du Coran **hors ligne** : tous les fichiers audio sont inclus dans l'application, aucune connexion n'est nécessaire.

L'application s'affiche sous le nom « Coran audio » sur Android.

## Fonctionnalités

- **Liste des 114 sourates** avec leur nom en français et en arabe.
- **Lecteur audio** : lecture et pause, sourate précédente et suivante, barre de progression avec durée.
- **Lecture continue** : enchaîne automatiquement sur la sourate suivante.
- **Répétition** : relit la même sourate en boucle.
- **Reprise** : l'application se souvient de la dernière sourate écoutée et de vos réglages de lecture.
- **Paramètres** : lecture automatique au lancement, volume, thème sombre ou clair.
- **Partage** de l'application depuis la barre du haut.
- **Rappel du vendredi** : chaque vendredi à 11h00, à l'heure du téléphone, une notification invite à lire la sourate Al-Kahf (La Caverne, n°18). Un appui sur la notification ouvre l'application et lance la sourate.

## Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) 3.38.1 ou plus récent (Dart 3.10.1 ou plus).
- Android Studio avec le SDK Android, ou Xcode pour iOS.
- Environ 110 Mo d'espace libre : les fichiers MP3 sont dans le dépôt.

## Installation et lancement

```bash
git clone https://github.com/nyembo24/mp3quran.git
cd mp3quran
flutter pub get
flutter run
```

Pour produire un APK Android :

```bash
flutter build apk --release
```

## Rappel du vendredi (notifications)

Le rappel est une notification **locale**, planifiée sur le téléphone : il fonctionne sans Internet et sans serveur.

- Il est planifié au démarrage de l'application, puis replanifié à chaque lancement pour suivre un éventuel changement de fuseau horaire.
- Sur Android, il est replanifié automatiquement après un redémarrage du téléphone.
- Au premier lancement, l'application demande l'autorisation d'afficher des notifications (Android 13 et plus, iOS). Si l'utilisateur refuse, le rappel ne s'affiche pas.
- Sur Android, l'heure est exacte quand le téléphone autorise les « alarmes exactes ». Sinon, Android peut décaler légèrement la notification.
- Certains fabricants (Xiaomi, Huawei, etc.) limitent les applications en arrière-plan. Si le rappel n'arrive pas, autorisez l'application à fonctionner en arrière-plan dans les réglages du téléphone ([dontkillmyapp.com](https://dontkillmyapp.com) donne la marche à suivre par marque).

Le code se trouve dans `lib/services/rappel_vendredi.dart` (jour, heure et texte de la notification).

## Structure du projet

```
lib/
├── main.dart                     # Point d'entrée, thème, initialisation du rappel
├── pages/
│   ├── home.dart                 # Écran de démarrage
│   ├── acceuil.dart              # Liste des sourates et lecteur audio
│   ├── parametre.dart            # Paramètres (lecture, volume, thème)
│   ├── a_propos.dart             # Page « À propos »
│   └── drawer.dart               # Menu latéral
└── services/
    └── rappel_vendredi.dart      # Notification du vendredi pour Al-Kahf
assets/
├── mp3/
│   ├── 001.mp3 … 114.mp3         # Récitations des 114 sourates
│   └── coran.json                # Numéro, nom français, nom arabe, fichier audio
├── images/                       # Images de l'interface
├── icon.png                      # Icône de l'application
└── images.jpeg                   # Logo affiché dans l'application
```

## Paquets utilisés

- [audioplayers](https://pub.dev/packages/audioplayers) : lecture des fichiers MP3.
- [shared_preferences](https://pub.dev/packages/shared_preferences) : sauvegarde des réglages et de la dernière sourate.
- [share_plus](https://pub.dev/packages/share_plus) : partage de l'application.
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications), [timezone](https://pub.dev/packages/timezone) et [flutter_timezone](https://pub.dev/packages/flutter_timezone) : rappel du vendredi à l'heure locale.

## Auteur

Morisho Nyembo ([@nyembo24](https://github.com/nyembo24)).
