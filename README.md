# Patrimonia

Application mobile Flutter de découverte du patrimoine : consultation de lieux, avis, favoris, planification de visites et météo en temps réel.

> Projet réalisé dans le cadre de l'atelier Cross-Platform (Flutter) — ISET Bizerte, Département Technologies de l'Informatique, DSI33, 2026-2027.

## Fonctionnalités

- Liste des lieux du patrimoine avec images, recherche et page d'accueil
- Détail d'un lieu (description, informations, météo, avis)
- Gestion des **favoris** (ajout / retrait, écran dédié)
- Consultation et ajout d'**avis**
- Planification d'une **visite** et écran **Mes visites**
- **Météo** du lieu via l'API Open-Meteo
- Chargement des lieux depuis un **fichier JSON hébergé sur GitHub** (`lieux.json`)
- Gestion des erreurs réseau (message et bouton de nouvel essai)
- Réglages de l'application

## Technologies

- Flutter / Dart
- `provider` pour la gestion d'état (favoris, réglages)
- `http` pour les appels réseau
- Données externes : fichier `lieux.json` (GitHub) et API [Open-Meteo](https://open-meteo.com/) (sans clé)

## Structure du projet

```
lib/
├── config/      # configuration API (URLs)
├── data/        # données locales de secours
├── models/      # Lieu, Avis, Meteo, Visite
├── providers/   # favoris_model, reglages_model
├── services/    # api_service, lieux_service, meteo_service
├── screens/     # home, detail, favoris, avis, visite, mes_visites
├── widgets/     # composants réutilisables
└── main.dart    # point d'entrée et navigation
```

## Installation et lancement

Prérequis : Flutter SDK installé (`flutter doctor` sans erreur bloquante).

```bash
git clone https://github.com/MarweniAnwar/Patrimonia.git
cd Patrimonia
flutter pub get
flutter run
```

## Configuration

Les adresses utilisées par l'application sont dans `lib/config/api_config.dart` :

- URL du fichier JSON des lieux (GitHub, branche `main`)
- URL de l'API Open-Meteo

Open-Meteo ne demande pas de clé API. Si vous ajoutez un service qui en demande une, ne la publiez jamais dans un dépôt public.

## APK

L'APK de release est disponible dans le dossier [`release/`](release/) :
`release/app-release.apk`



## Journal d'utilisation de l'IA

Voir [`JOURNAL_IA.md`](JOURNAL_IA.md).

## Auteur

- **Anwar Marweni** — développement complet (projet réalisé seul)
