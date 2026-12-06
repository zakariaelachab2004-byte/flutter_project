# RAJAVERDE

RAJAVERDE est une application de vente de vêtements inspirée du Raja Club Athletic, développée avec Flutter, Firebase et l'intelligence artificielle.

## Fonctionnalités

- Authentification des utilisateurs.
- Consultation du catalogue de vêtements.
- Consultation des détails d'un vêtement.
- Ajout et suppression des articles du panier.
- Calcul automatique du montant total.
- Consultation et modification du profil utilisateur.
- Modification du mot de passe.
- Ajout de nouveaux vêtements.
- Classification automatique des vêtements avec CLIP.
- Interface moderne et responsive inspirée de l'identité rajaouie.

## Technologies utilisées

- Flutter et Dart
- Firebase Authentication
- Cloud Firestore
- JavaScript
- Transformers.js
- CLIP ViT-B/32
- WebAssembly
- Hugging Face

## Comptes de test

| Login | Mot de passe |
|---|---|
| user1 | dimadimaraja |
| user2 | dimadimaraja2  |

## Installation

### Prérequis

- Flutter SDK
- Google Chrome
- Git
- Une connexion Internet

### Configuration de Firebase

La configuration Firebase est déjà intégrée dans le fichier `lib/firebase_options.dart`.

Aucune configuration supplémentaire de Firebase n'est nécessaire pour utiliser le projet existant.

### Lancement de l'application Flutter

Depuis la racine du projet :

```bash
flutter pub get
flutter run -d chrome
```

Aucun serveur backend supplémentaire ni aucune clé API d'intelligence artificielle ne sont nécessaires.

## Intelligence artificielle

Lors de l'ajout d'un vêtement, l'utilisateur sélectionne une image. Celle-ci est redimensionnée et compressée avant d'être analysée par le modèle `Xenova/clip-vit-base-patch32`.

Le modèle CLIP est exécuté directement dans le navigateur grâce à Transformers.js et WebAssembly.

La classification repose sur une approche Zero-Shot Image Classification permettant d'identifier automatiquement les catégories suivantes :

- Haut
- Short
- Pantalon
- Veste
- Accessoire

La catégorie est renseignée automatiquement dans le formulaire et ne peut pas être modifiée manuellement.

Le score de classification est également affiché à l'utilisateur.

Les informations du vêtement et son image encodée en Base64 sont ensuite enregistrées dans Cloud Firestore.

Le modèle est téléchargé automatiquement lors de sa première utilisation. Aucun téléchargement manuel ni aucune clé API externe ne sont nécessaires.

L'intégration actuelle de l'intelligence artificielle est conçue pour Flutter Web.

## Contexte académique

TP2 - Développement Mobile  
MIAGE - EMSI  
Année universitaire 2026-2027

Réalisé par : Zakaria EL ACHAB

RAJAVERDE est un projet universitaire indépendant inspiré du Raja Club Athletic et non une boutique officielle du club.